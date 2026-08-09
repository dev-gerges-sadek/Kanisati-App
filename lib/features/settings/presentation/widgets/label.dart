
import 'package:flutter/material.dart';

class GroupLabel extends StatelessWidget {
  final String label;
  const GroupLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 4, right: 4),
        child: Text(label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.1,
            )),
      );
}