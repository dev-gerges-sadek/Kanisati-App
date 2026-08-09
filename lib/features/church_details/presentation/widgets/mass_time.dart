
import 'package:flutter/material.dart';

class MassTimes extends StatelessWidget {
  final List<String> times;
  final Color primary;
  const MassTimes({super.key, required this.times, required this.primary});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: times
            .map((t) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: primary.withOpacity(0.25)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.access_time_rounded,
                        size: 13, color: primary),
                    const SizedBox(width: 5),
                    Text(t,
                        style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ]),
                ))
            .toList(),
      );
}
