/// Sends each completed order's confirmation email, with a Supabase Auth
/// magic link, over SMTP (by default to Papercut on localhost:2525).
///
/// Why a local worker: the hosted `complete-order` Edge Function runs in
/// Supabase's cloud, so it can't reach an SMTP server on this machine. This
/// process runs next to Papercut and treats the `order` table as an outbox:
/// every ~2 seconds it picks up orders whose `email_sent_at` is null,
/// generates a fresh magic link for `magic_link_email`, sends the email, and
/// sets `email_sent_at`.
///
/// Run (from the repo root):
///   cd tools/email_worker
///   dart run bin/email_worker.dart
///
/// Check the SMTP side alone (no Supabase key needed): sends one sample
/// confirmation email and exits.
///   dart run bin/email_worker.dart --test you@example.com
///
/// Settings come from the environment or tools/email_worker/.env (see
/// .env.example). SUPABASE_SECRET_KEY is required and must never be
/// committed or shipped in the app.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:supabase/supabase.dart';

Future<void> main(List<String> args) async {
  if (args.isNotEmpty && args.first == '--test') {
    final config = Config.load(requireSecretKey: false);
    final to = args.length > 1 ? args[1] : 'test@example.com';
    await EmailWorker.sendTestEmail(config, to);
    stdout.writeln(
      'Sent a test email to $to via smtp://${config.smtpHost}:${config.smtpPort}',
    );
    return;
  }

  final config = Config.load();
  final worker = EmailWorker(config);
  stdout.writeln(
    'Email worker: ${config.supabaseUrl} -> '
    'smtp://${config.smtpHost}:${config.smtpPort} '
    '(every ${config.pollInterval.inSeconds}s). Ctrl+C to stop.',
  );
  await worker.run();
}

class Config {
  Config({
    required this.supabaseUrl,
    required this.secretKey,
    required this.smtpHost,
    required this.smtpPort,
    required this.from,
    required this.fallbackAppUrl,
    required this.pollInterval,
  });

  final String supabaseUrl;
  final String secretKey;
  final String smtpHost;
  final int smtpPort;
  final Address from;

  /// Where magic links return when an order has no `app_origin`.
  final String fallbackAppUrl;
  final Duration pollInterval;

  /// Environment variables win over tools/email_worker/.env.
  factory Config.load({bool requireSecretKey = true}) {
    final file = File('.env');
    final values = <String, String>{
      if (file.existsSync()) ..._parseEnv(file.readAsLinesSync()),
      ...Platform.environment,
    };
    String get(String key, [String? fallback]) {
      final value = values[key] ?? fallback;
      if (value == null || value.isEmpty) {
        stderr.writeln('Missing $key (set it in the environment or .env).');
        exit(64);
      }
      return value;
    }

    return Config(
      supabaseUrl: get(
        'SUPABASE_URL',
        'https://alrredmofclplpaezvua.supabase.co',
      ),
      secretKey: requireSecretKey
          ? get('SUPABASE_SECRET_KEY')
          : values['SUPABASE_SECRET_KEY'] ?? '',
      smtpHost: get('SMTP_HOST', 'localhost'),
      smtpPort: int.parse(get('SMTP_PORT', '2525')),
      from: Address(
        get('MAIL_FROM', 'tickets@throughthenoise.test'),
        get('MAIL_FROM_NAME', 'Through The Noise'),
      ),
      fallbackAppUrl: get('APP_URL', 'http://localhost:5000'),
      pollInterval: Duration(seconds: int.parse(get('POLL_SECONDS', '2'))),
    );
  }

  static Map<String, String> _parseEnv(List<String> lines) => {
    for (final line in lines)
      if (line.trim().isNotEmpty && !line.trimLeft().startsWith('#'))
        if (line.indexOf('=') case final i when i > 0)
          line.substring(0, i).trim(): line.substring(i + 1).trim(),
  };
}

class EmailWorker {
  EmailWorker(this.config)
    : _db = SupabaseClient(
        config.supabaseUrl,
        config.secretKey,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      ),
      _smtp = _smtpServer(config);

  /// Papercut speaks plain SMTP without TLS or a login, which mailer
  /// refuses unless told otherwise. Never use these settings for a real
  /// mail server.
  static SmtpServer _smtpServer(Config config) => SmtpServer(
    config.smtpHost,
    port: config.smtpPort,
    allowInsecure: true,
    ignoreBadCertificate: true,
  );

  /// Sends a sample confirmation email to [to], to check the SMTP setup.
  static Future<void> sendTestEmail(Config config, String to) async {
    final sample = <String, dynamic>{
      'order_number': 1000,
      'subtotal_cents': 2400,
      'tax_cents': 144,
      'total_cents': 2544,
      'items': [
        {'name': 'Sample seat', 'price_cents': 1200},
        {'name': 'Sample seat', 'price_cents': 1200},
      ],
    };
    const link = 'https://example.invalid/this-is-a-test-magic-link';
    final message = Message()
      ..from = config.from
      ..recipients.add(to)
      ..subject = 'TEST - Your Through The Noise tickets - order 1000'
      ..text = _text(sample, link)
      ..html = _html(sample, link);
    await send(
      message,
      _smtpServer(config),
      timeout: const Duration(seconds: 15),
    );
  }

  final Config config;
  final SupabaseClient _db;
  final SmtpServer _smtp;

  /// Orders whose email failed, and when to try again (backs off up to 5
  /// minutes so a broken order doesn't flood the log).
  final _retryAt = <String, DateTime>{};
  final _failures = <String, int>{};

  bool _busy = false;

  Future<void> run() async {
    await _tick(); // send anything that queued up while the worker was off
    Timer.periodic(config.pollInterval, (_) => _tick());
    await ProcessSignal.sigint.watch().first;
    _db.dispose();
    exit(0);
  }

  Future<void> _tick() async {
    if (_busy) return; // the previous tick is still sending
    _busy = true;
    try {
      final orders = await _db
          .from('order')
          .select(
            'id, order_number, email, magic_link_email, app_origin, '
            'subtotal_cents, tax_cents, total_cents, items, created_at',
          )
          .isFilter('email_sent_at', null)
          .order('order_number')
          .limit(10);
      for (final order in orders) {
        final id = order['id'] as String;
        final retryAt = _retryAt[id];
        if (retryAt != null && DateTime.now().isBefore(retryAt)) continue;
        await _send(order);
      }
    } catch (e) {
      stderr.writeln('Could not read pending orders: $e');
    } finally {
      _busy = false;
    }
  }

  Future<void> _send(Map<String, dynamic> order) async {
    final id = order['id'] as String;
    final number = order['order_number'] as int;
    final to = order['magic_link_email'] as String;
    try {
      // A fresh link each time: magic links are single-use login
      // credentials that expire, so they're never stored.
      final origin = (order['app_origin'] as String?) ?? config.fallbackAppUrl;
      final link = await _db.auth.admin.generateLink(
        type: GenerateLinkType.magiclink,
        email: to,
        redirectTo: '$origin/my-tickets',
      );

      final message = Message()
        ..from = config.from
        ..recipients.add(to)
        ..subject = 'Your Through The Noise tickets - order $number'
        ..text = _text(order, link.properties.actionLink)
        ..html = _html(order, link.properties.actionLink);
      await send(message, _smtp, timeout: const Duration(seconds: 15));

      // Only mark it sent if nobody else did; a second worker would then
      // skip it on its next read.
      await _db
          .from('order')
          .update({'email_sent_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', id)
          .isFilter('email_sent_at', null);
      _retryAt.remove(id);
      _failures.remove(id);
      stdout.writeln('Sent order $number to $to');
    } catch (e) {
      final failures = (_failures[id] ?? 0) + 1;
      _failures[id] = failures;
      final wait = Duration(seconds: (2 << failures).clamp(4, 300));
      _retryAt[id] = DateTime.now().add(wait);
      stderr.writeln(
        'Order $number: send failed ($e); retrying in ${wait.inSeconds}s',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Email body
  // ---------------------------------------------------------------------------

  static String _money(Object? cents) =>
      '\$${((cents as num? ?? 0) / 100).toStringAsFixed(2)}';

  static List<Map<String, dynamic>> _items(Map<String, dynamic> order) =>
      ((order['items'] as List?) ?? const []).cast<Map<String, dynamic>>();

  static String _text(Map<String, dynamic> order, String magicLink) {
    final lines = [
      'Thank you for your purchase!',
      '',
      'Confirmation number: ${order['order_number']}',
      '',
      for (final item in _items(order))
        '- ${item['name']}: ${_money(item['price_cents'])}',
      '',
      'Subtotal: ${_money(order['subtotal_cents'])}',
      'Sales tax: ${_money(order['tax_cents'])}',
      'Total paid: ${_money(order['total_cents'])}',
      '',
      'View your tickets on any device with this sign-in link',
      '(it works once and expires; ask for a new one if it does):',
      magicLink,
    ];
    return lines.join('\n');
  }

  static String _html(Map<String, dynamic> order, String magicLink) {
    const esc = HtmlEscape();
    final rows = _items(order)
        .map(
          (item) =>
              '<tr><td>${esc.convert('${item['name']}')}</td>'
              '<td align="right">${_money(item['price_cents'])}</td></tr>',
        )
        .join();
    final link = esc.convert(magicLink);
    return '''
<div style="font-family: sans-serif; max-width: 520px">
  <h1>Thank you for your purchase!</h1>
  <p style="font-size: 18px">Confirmation number:
    <strong>${order['order_number']}</strong></p>
  <table width="100%" cellpadding="4">
    $rows
    <tr><td>Subtotal</td><td align="right">${_money(order['subtotal_cents'])}</td></tr>
    <tr><td>Sales tax</td><td align="right">${_money(order['tax_cents'])}</td></tr>
    <tr><td><strong>Total paid</strong></td>
        <td align="right"><strong>${_money(order['total_cents'])}</strong></td></tr>
  </table>
  <p><a href="$link" style="display: inline-block; padding: 12px 20px;
     background: #E03C31; color: #fff; text-decoration: none">
     View your tickets</a></p>
  <p style="color: #666; font-size: 12px">This sign-in link works once and
    expires. It signs you in to the account that holds these tickets.</p>
</div>''';
  }
}
