import 'package:flutter/material.dart';

/// A quantity with − and + buttons either side.
///
/// It holds no state of its own: it shows [value] and reports the wanted
/// value through [onChanged], so the parent decides what is saved. The −
/// button is disabled at [min] and + at [max]. A null [onChanged] disables
/// both (e.g. while a change is saving).
class QuantityCounter extends StatelessWidget {
  const QuantityCounter({
    super.key,
    required this.value,
    this.min = 1,
    this.max = 99,
    this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onChanged = this.onChanged;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: Colors.white)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Remove one',
            icon: const Icon(Icons.remove),
            onPressed: onChanged == null || value <= min
                ? null
                : () => onChanged(value - 1),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
              semanticsLabel: 'Quantity $value',
            ),
          ),
          IconButton(
            tooltip: 'Add one',
            icon: const Icon(Icons.add),
            onPressed: onChanged == null || value >= max
                ? null
                : () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}
