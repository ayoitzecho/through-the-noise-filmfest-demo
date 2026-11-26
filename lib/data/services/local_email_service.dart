/// SECURITY WARNING: This service is set up for local testing.
/// Do not use this in production code. In a real environment, emails should be
/// handled by remote servers
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart'; // Unverified publisher
import 'package:mailer/smtp_server.dart'; // Unverified publisher

void sendEmail(String magicLink) async {
  String username = 'no-reply@throughthenoise.fest';

  final smtpServer = SmtpServer(Platform.localHostname, port: 2525);
  // Use the SmtpServer class to configure any other SMTP server:
  // final smtpServer = SmtpServer('smtp.domain.com');

  final message = Message()
    ..from = Address(username, 'Through The Noise')
    ..recipients.add('you@example.com')
    ..subject = 'Thank you for your purchase!'
    ..text = 'This is the plain text.\nThis is line 2 of the text part.'
    ..html = "<h1>Test</h1>\n<p>Hey! Here's some HTML content</p>";

  try {
    final sendReport = await send(message, smtpServer);
    debugPrint('Message sent: $sendReport');
  } on MailerException catch (e) {
    debugPrint('Message not sent.');
    for (var p in e.problems) {
      debugPrint('Problem: ${p.code}: ${p.msg}');
    }
  }
}
