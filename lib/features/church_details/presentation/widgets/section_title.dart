
import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const SectionTitle(
      {super.key, required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 7),
        Text(title,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 15, color: color)),
        const SizedBox(width: 8),
        Expanded(
            child: Container(height: 1, color: color.withOpacity(0.2))),
      ]);
}
