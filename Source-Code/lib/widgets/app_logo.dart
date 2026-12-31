import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 88, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppTheme.primaryBlue,
      borderRadius: BorderRadius.circular(size * 0.28),
      boxShadow: [
        BoxShadow(
          color: AppTheme.navyBlue.withValues(alpha: 0.16),
          blurRadius: size * 0.22,
          offset: Offset(0, size * 0.08),
        ),
      ],
    ),
    child: Icon(
      Icons.directions_transit_rounded,
      size: size * 0.62,
      color: AppTheme.navyBlue,
    ),
  );
}
