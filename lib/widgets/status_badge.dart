import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;

    switch (status.toLowerCase()) {
      case 'completed':
        bg = AppTheme.success.withValues(alpha: 0.15);
        fg = AppTheme.success;
        border = AppTheme.success.withValues(alpha: 0.4);
        break;
      case 'failed':
        bg = AppTheme.error.withValues(alpha: 0.15);
        fg = AppTheme.error;
        border = AppTheme.error.withValues(alpha: 0.4);
        break;
      case 'scanning':
      case 'pending':
        bg = AppTheme.warning.withValues(alpha: 0.15);
        fg = AppTheme.warning;
        border = AppTheme.warning.withValues(alpha: 0.4);
        break;
      default:
        bg = AppTheme.info.withValues(alpha: 0.15);
        fg = AppTheme.info;
        border = AppTheme.info.withValues(alpha: 0.4);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
