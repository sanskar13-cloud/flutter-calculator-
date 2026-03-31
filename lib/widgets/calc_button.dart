import 'package:flutter/material.dart';

class CalcButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color _color; // ✅ computed once at construction

  CalcButton({
    super.key,
    required this.text,
    required this.onTap,
    this.onLongPress,
  }) : _color = _getColor(text); // ✅ not called on every build

  static Color _getColor(String text) {
    if (text == 'C') return Colors.redAccent;
    if (text == '=') return Colors.green;
    if ('÷×-+'.contains(text)) return Colors.orange;
    return const Color(0xFF2A2A2A);
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: _color, // ✅ uses cached value
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            onLongPress: onLongPress,
            child: SizedBox(
              height: 65,
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
