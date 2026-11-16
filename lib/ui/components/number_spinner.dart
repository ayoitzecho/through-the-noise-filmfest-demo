import 'package:flutter/material.dart';

class NumberSpinner extends StatefulWidget {
  final int min;
  final int max;
  final int initialValue;
  final ValueChanged<int>? onChanged;

  const NumberSpinner({
    super.key,
    this.min = 0,
    this.max = 100,
    this.initialValue = 1,
    this.onChanged,
  });

  @override
  State<NumberSpinner> createState() => _NumberSpinnerState();
}

class _NumberSpinnerState extends State<NumberSpinner> {
  late int _value;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
    _controller = TextEditingController(text: '$_value');
  }

  void _updateValue(int newValue) {
    if (newValue >= widget.min && newValue <= widget.max) {
      setState(() {
        _value = newValue;
        _controller.text = '$_value';
      });
      widget.onChanged?.call(_value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        onSubmitted: (val) => _updateValue(int.tryParse(val) ?? _value),
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          suffixIcon: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: () => _updateValue(_value + 1),
                child: const Icon(Icons.arrow_drop_up, size: 20),
              ),
              InkWell(
                onTap: () => _updateValue(_value - 1),
                child: const Icon(Icons.arrow_drop_down, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
