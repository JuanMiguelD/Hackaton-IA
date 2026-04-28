import 'package:flutter/material.dart';

class VibrationMonitor extends StatelessWidget {
  final double level;

  const VibrationMonitor({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vibración del Cuello',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                '${(level * 100).toInt()}%',
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: level,
              minHeight: 8,
              color: Colors.cyanAccent,
              backgroundColor: Colors.white10,
            ),
          ),
        ],
      ),
    );
  }
}
