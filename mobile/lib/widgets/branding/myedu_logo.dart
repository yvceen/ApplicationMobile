import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';

class MyEduLogo extends StatelessWidget {
  const MyEduLogo({
    super.key,
    this.size = 56,
    this.showWordmark = true,
    this.compact = false,
    this.textColor,
  });

  final double size;
  final bool showWordmark;
  final bool compact;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? AppColors.text;
    final l10n = AppLocalizations.of(context);

    return Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.all(size * 0.08),
            child: Image.asset(
              'assets/branding/myedu_logo.jpg',
              fit: BoxFit.contain,
            ),
          ),
        ),
        if (showWordmark) ...[
          SizedBox(width: compact ? 10 : 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: effectiveTextColor,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.brandTagline,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: effectiveTextColor.withValues(alpha: 0.8),
                    ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
