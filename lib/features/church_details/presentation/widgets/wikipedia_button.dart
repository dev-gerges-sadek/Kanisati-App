
import 'package:flutter/material.dart';

class WikiButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const WikiButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.language_rounded,
                size: 18, color: Colors.blueGrey),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            const SizedBox(width: 4),
            const Icon(Icons.open_in_new, size: 14, color: Colors.blueGrey),
          ]),
        ),
      );
}
