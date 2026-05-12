import 'package:flutter/material.dart';
import 'package:joggapp/core/color.dart';

class Statitem extends StatelessWidget {
  final IconData icon;
  final String value;

  const Statitem({super.key, required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: TColor.textcolor),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
