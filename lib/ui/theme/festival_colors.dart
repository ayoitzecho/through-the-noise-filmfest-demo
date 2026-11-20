import 'package:flutter/material.dart';

/// Festival brand colors, available anywhere via
/// `Theme.of(context).extension<FestivalColors>()!`.
@immutable
class FestivalColors extends ThemeExtension<FestivalColors> {
  const FestivalColors({
    required this.day1,
    required this.day2,
    required this.day3,
    required this.onDay,
    required this.scheduleItem,
    required this.onScheduleItem,
  });

  /// Blue: first festival day.
  final Color day1;

  /// Red: second festival day.
  final Color day2;

  /// Yellow: third festival day.
  final Color day3;

  /// Text drawn on top of a day box.
  final Color onDay;

  /// Background of an event row in the schedule.
  final Color scheduleItem;

  /// Text and icons drawn on an event row.
  final Color onScheduleItem;

  static const standard = FestivalColors(
    day1: Color(0xFF62B5E5),
    day2: Color(0xFFE03C31),
    day3: Color(0xFFFFC72C),
    onDay: Color(0xFF2D2926),
    scheduleItem: Color(0xFFD0D3D4),
    onScheduleItem: Color(0xFF2D2926),
  );

  /// Color for the festival day at [index] (0 = first day). Wraps around if
  /// the festival ever runs longer than three days.
  Color dayColor(int index) => [day1, day2, day3][index % 3];

  @override
  FestivalColors copyWith({
    Color? day1,
    Color? day2,
    Color? day3,
    Color? onDay,
    Color? scheduleItem,
    Color? onScheduleItem,
  }) => FestivalColors(
    day1: day1 ?? this.day1,
    day2: day2 ?? this.day2,
    day3: day3 ?? this.day3,
    onDay: onDay ?? this.onDay,
    scheduleItem: scheduleItem ?? this.scheduleItem,
    onScheduleItem: onScheduleItem ?? this.onScheduleItem,
  );

  @override
  FestivalColors lerp(FestivalColors? other, double t) {
    if (other == null) return this;
    return FestivalColors(
      day1: Color.lerp(day1, other.day1, t)!,
      day2: Color.lerp(day2, other.day2, t)!,
      day3: Color.lerp(day3, other.day3, t)!,
      onDay: Color.lerp(onDay, other.onDay, t)!,
      scheduleItem: Color.lerp(scheduleItem, other.scheduleItem, t)!,
      onScheduleItem: Color.lerp(onScheduleItem, other.onScheduleItem, t)!,
    );
  }
}
