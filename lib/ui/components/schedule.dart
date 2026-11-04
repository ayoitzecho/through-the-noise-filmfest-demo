import 'package:flutter/material.dart';

class Schedule extends StatelessWidget {
  const Schedule({super.key});

  @override
  Widget build(BuildContext context) {
    final testDate = DateTime.utc(2026, 3, 27, 21, 0, 0);
    return _scheduleDay(testDate, Color(0xFF62B5E5), "Opening Night", [
      _scheduleItem(
        "Opening Ceremony",
        testDate,
        "IPIC Theater",
        null,
        context,
      ),
    ]);
  }

  Widget _scheduleDay(
    DateTime date,
    Color color,
    String? description,
    List<Widget> items,
  ) {
    return Row(
      children: [
        Flexible(
          flex: 1,
          child: Container(
            decoration: BoxDecoration(color: color),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                Text("${date.month}/${date.day}"),
                Text(description ?? ""),
              ],
            ),
          ),
        ),
        Flexible(
          flex: 3,
          child: Column(
            mainAxisAlignment: .spaceAround,
            children: List.from(items),
          ),
        ),
      ],
    );
  }

  Widget _scheduleItem(
    String title,
    DateTime time,
    String location,
    String? description,
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final localTime = time.toLocal();
    return Container(
      decoration: BoxDecoration(color: Color(0xFFD0D3D4)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: .spaceAround,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Color(0xFF2D2926),
              ),
            ),
            Text(
              "${localTime.hour}:${localTime.minute} EST",
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Color(0xFF2D2926),
              ),
            ),
            Text(
              location,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Color(0xFF2D2926),
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.arrow_downward),
              color: Color(0xFF2D2926),
            ),
          ],
        ),
      ),
    );
  }
}
