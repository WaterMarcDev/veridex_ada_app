import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ScoreCircle extends StatelessWidget {
  final int score;
  final double size;
  final String label;

  const ScoreCircle({
    super.key,
    required this.score,
    this.size = 120,
    this.label = 'Score',
  });

  @override
  Widget build(BuildContext context) {
    final scoreColor = AppTheme.getScoreColor(score);
    final hasLabel = label.trim().isNotEmpty;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: size * 0.08,
              valueColor: AlwaysStoppedAnimation<Color>(
                scoreColor.withValues(alpha: 0.15),
              ),
            ),
          ),
          // Filled score progress ring
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: (score.clamp(0, 100)) / 100.0,
              strokeWidth: size * 0.08,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
            ),
          ),
          // Score Value and Label in center with scaleDown guard
          Padding(
            padding: EdgeInsets.all(size * 0.12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$score',
                    style: TextStyle(
                      color: AppTheme.textWhite,
                      fontSize: size * 0.34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.0,
                    ),
                  ),
                  if (hasLabel) ...[
                    const SizedBox(height: 2),
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: size * 0.11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
