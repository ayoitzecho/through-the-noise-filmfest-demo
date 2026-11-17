import 'package:flutter/material.dart';
import 'package:through_the_noise_demo/main.dart';
import 'package:ticketcher/ticketcher.dart';

Widget ticketButton(String text, Function() onTap) {
  return InkWell(
    onTap: onTap,
    hoverColor: Colors.transparent,
    splashColor: Colors.transparent,
    child: SizedBox(
      width: 450,
      height: 100,
      child: Ticketcher.horizontal(
        notchRadius: 0.0,
        decoration: TicketcherDecoration(
          backgroundColor: Color(0xFF1C1F2A),
          border: Border.all(color: Colors.white),
          borderRadius: .zero,
          punchHoles: [PunchHole(alignment: Alignment.centerRight, radius: 32)],
          divider: .dashed(thickness: 4, dashWidth: 2, dashSpace: 2),
        ),
        sections: [
          Section(
            widthFactor: 4,
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              text,
              style: theme.textTheme.displayLarge?.copyWith(fontSize: 48),
            ),
          ),
          Section(
            widthFactor: 1,
            padding: EdgeInsets.all(20),
            child: SizedBox(width: 1),
          ),
        ],
      ),
    ),
  );
}
