import 'package:flutter/material.dart';
import 'package:ticketcher/ticketcher.dart';

/// Width of every festival ticket. The image section is square (this tall)
/// and the details section is half as tall.
const double festivalTicketWidth = 320;

/// A ticket for one screening: the poster, then date, time, row and seat in
/// a 2x2 grid with a barcode underneath.
class MovieTicket extends StatelessWidget {
  const MovieTicket({
    super.key,
    required this.image,
    required this.date,
    required this.time,
    required this.row,
    required this.seat,
    required this.code,
  });

  /// The poster, e.g. `AssetImage('assets/movie_ex_machina.png')` or a
  /// `NetworkImage` from storage.
  final ImageProvider image;
  final String date;
  final String time;
  final String row;
  final String seat;

  /// The value the barcode encodes.
  final String code;

  @override
  Widget build(BuildContext context) {
    return _VerticalTicket(
      image: image,
      // Posters are portrait: keep the top (title art) in the square crop.
      imageAlignment: Alignment.topCenter,
      details: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Field(label: 'Date', value: date),
              ),
              Expanded(
                child: _Field(label: 'Time', value: time),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _Field(label: 'Row', value: row),
              ),
              Expanded(
                child: _Field(label: 'Seat', value: seat),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(child: SampleBarcode(code: code)),
        ],
      ),
    );
  }
}

/// A festival pass: the pass art, then the festival dates and the pass
/// holder's name with a barcode underneath.
class PassTicket extends StatelessWidget {
  const PassTicket({
    super.key,
    required this.image,
    required this.festivalDates,
    required this.holderName,
    required this.code,
  });

  /// The pass art, e.g. `AssetImage('assets/pass_broadcast.png')`.
  final ImageProvider image;

  /// e.g. "March 26–28, 2027"
  final String festivalDates;
  final String holderName;

  /// The value the barcode encodes.
  final String code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _VerticalTicket(
      image: image,
      details: Column(
        children: [
          Text(
            festivalDates,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          Text(
            holderName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(child: SampleBarcode(code: code)),
        ],
      ),
    );
  }
}

/// The shared ticket shape: a square image section above a details section
/// half its height, styled like `TicketButton`.
class _VerticalTicket extends StatelessWidget {
  const _VerticalTicket({
    required this.image,
    required this.details,
    this.imageAlignment = Alignment.center,
  });

  final ImageProvider image;
  final Alignment imageAlignment;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    return Ticketcher.vertical(
      width: festivalTicketWidth,
      notchRadius: 14,
      decoration: TicketcherDecoration(
        backgroundColor: const Color(0xFF1C1F2A),
        border: Border.all(color: Colors.white),
        borderRadius: TicketRadius.zero,
        divider: TicketDivider.dashed(
          color: Colors.white,
          thickness: 2,
          dashWidth: 6,
          dashSpace: 4,
        ),
      ),
      sections: [
        // 1:1 image. Drawn as the section background so the ticket's
        // outline and notches clip it.
        Section(
          padding: EdgeInsets.zero,
          backgroundImage: image,
          backgroundImageAlignment: imageAlignment,
          child: const SizedBox(height: festivalTicketWidth),
        ),
        // Half as tall as the image.
        Section(
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: festivalTicketWidth / 2,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
              child: details,
            ),
          ),
        ),
      ],
    );
  }
}

/// A small label above its value, for the movie ticket's grid.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 11,
            letterSpacing: 1.5,
            color: Colors.white70,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// A sample barcode drawn from [code]'s characters. It looks like a barcode
/// but is not a real symbology, so scanners won't read it; swap in a
/// barcode package (e.g. `barcode_widget`) when tickets need to scan.
class SampleBarcode extends StatelessWidget {
  const SampleBarcode({super.key, required this.code, this.color});

  final String code;

  /// Bar color. Defaults to white, for the dark ticket.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Barcode $code',
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _BarcodePainter(code: code, color: color ?? Colors.white),
        ),
      ),
    );
  }
}

/// Barcode placeholder: Adding custom dependency soon
class _BarcodePainter extends CustomPainter {
  _BarcodePainter({required this.code, required this.color})
    : _modules = _encode(code);

  final String code;
  final Color color;
  final List<bool> _modules;

  /// Start guard, then each character's 8 bits followed by a gap, then an
  /// end guard. `true` = a bar module.
  static List<bool> _encode(String code) => [
    true,
    false,
    true,
    false,
    for (final unit in code.codeUnits) ...[
      for (var bit = 7; bit >= 0; bit--) (unit >> bit) & 1 == 1,
      false,
    ],
    true,
    false,
    true,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final moduleWidth = size.width / _modules.length;
    // Merge runs of bar modules into one rect each, so adjacent bars don't
    // show hairline seams.
    var start = -1;
    for (var i = 0; i <= _modules.length; i++) {
      final isBar = i < _modules.length && _modules[i];
      if (isBar && start < 0) start = i;
      if (!isBar && start >= 0) {
        canvas.drawRect(
          Rect.fromLTWH(
            start * moduleWidth,
            0,
            (i - start) * moduleWidth,
            size.height,
          ),
          paint,
        );
        start = -1;
      }
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) =>
      old.code != code || old.color != color;
}
