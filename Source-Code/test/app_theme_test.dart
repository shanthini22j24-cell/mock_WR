import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:transport_schedule_notebook/theme/app_theme.dart';

void main() {
  test('provides light and dark Material 3 color schemes', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    expect(AppTheme.light.colorScheme.primary, AppTheme.primaryBlue);
    expect(AppTheme.light.colorScheme.onPrimary, AppTheme.navyBlue);
    expect(AppTheme.light.colorScheme.secondary, AppTheme.navyBlue);

    expect(AppTheme.dark.useMaterial3, isTrue);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(AppTheme.dark.textTheme.titleLarge?.fontSize, 20);
    expect(AppTheme.light.textTheme.titleLarge?.fontSize, 20);
    expect(
      AppTheme.dark.colorScheme.primary,
      isNot(AppTheme.light.colorScheme.primary),
    );
    expect(
      AppTheme.dark.scaffoldBackgroundColor,
      isNot(AppTheme.light.scaffoldBackgroundColor),
    );
  });

  test('shares rounded card and filled input styles', () {
    expect(AppTheme.light.cardTheme.shape, isA<RoundedRectangleBorder>());
    expect(AppTheme.light.inputDecorationTheme.filled, isTrue);
    expect(
      AppTheme.light.inputDecorationTheme.enabledBorder,
      isA<OutlineInputBorder>(),
    );
  });
}
