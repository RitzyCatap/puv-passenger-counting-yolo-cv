import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final bool darkBackground;
  final bool showTagline;
  final double size;

  const BrandLogo({
    super.key,
    this.darkBackground = false,
    this.showTagline = true,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final mainColor = darkBackground ? AppColors.textLight : AppColors.primary;

    final accentColor = darkBackground
        ? AppColors.accent
        : AppColors.chartGreen;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.22),
          child: Image.asset(
            'assets/sakaysense_logo.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
        SizedBox(width: size * 0.22),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: size * 0.46,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(
                      text: 'Sakay',
                      style: TextStyle(color: mainColor),
                    ),
                    TextSpan(
                      text: 'Sense',
                      style: TextStyle(color: accentColor),
                    ),
                  ],
                ),
              ),
              if (showTagline) ...[
                const SizedBox(height: 4),
                Text(
                  'Smarter counting. Better journeys.',
                  style: TextStyle(
                    fontSize: size * 0.21,
                    fontWeight: FontWeight.w400,
                    color: darkBackground
                        ? AppColors.sidebarText
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
