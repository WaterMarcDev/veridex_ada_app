import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../theme/app_theme.dart';

class BrandHeader extends StatelessWidget {
  final VoidCallback? onSettingsTap;

  const BrandHeader({super.key, this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    final scanProvider = context.watch<ScanProvider>();
    final isHealthy = scanProvider.isServerHealthy;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Brand Logo & Badge
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 125, maxHeight: 28),
                      child: Image.asset(
                        'assets/images/veridex-logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Text(
                          'VERIDEX',
                          style: TextStyle(
                            color: AppTheme.textWhite,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppTheme.accent.withValues(alpha: 0.35),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'ADA',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Server status indicator pill + Settings button
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Tooltip(
                  message: isHealthy == true
                      ? 'Backend API Connected (${scanProvider.serverVersion ?? "v1.0.0"})'
                      : 'Backend API Offline or Unreachable',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.bgInput,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isHealthy == true
                                ? AppTheme.success
                                : (isHealthy == false ? AppTheme.error : AppTheme.textMuted),
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (!isCompact) ...[
                          const SizedBox(width: 5),
                          Text(
                            isHealthy == true ? 'API Live' : (isHealthy == false ? 'API Offline' : 'Connecting'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textBody,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (onSettingsTap != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined, size: 18, color: AppTheme.textBody),
                    tooltip: 'Backend Settings',
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: onSettingsTap,
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}
