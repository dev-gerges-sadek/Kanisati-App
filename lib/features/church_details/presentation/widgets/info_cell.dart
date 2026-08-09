
import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';

class InfoCell extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const InfoCell(
      {super.key, required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 3),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 13)),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textGrey),
              textAlign: TextAlign.center),
        ]),
      );
}
