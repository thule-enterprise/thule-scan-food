import 'package:flutter/material.dart';

class ScoreGauge extends StatelessWidget {
  final int score;
  const ScoreGauge({super.key, required this.score});

  Color get _color {
    if (score >= 7) return Colors.green.shade600;
    if (score >= 4) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 70, height: 70,
              child: CircularProgressIndicator(
                value: score / 10,
                strokeWidth: 6,
                backgroundColor: _color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(_color),
              ),
            ),
            Text("$score", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _color)),
          ],
        ),
        const SizedBox(height: 4),
        Text("SCORE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: _color.withOpacity(0.7))),
      ],
    );
  }
}
