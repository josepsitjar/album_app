import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/ui/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme applies web brand and semantic colors', () {
      final theme = AppTheme.light();
      final semantic = theme.extension<AppSemanticColors>();

      expect(theme.colorScheme.primary, const Color(0xFFF4623A));
      expect(theme.colorScheme.secondary, const Color(0xFF26A69A));
      expect(theme.colorScheme.tertiary, const Color(0xFF9C27B0));
      expect(theme.colorScheme.error, const Color(0xFFC10015));

      expect(semantic, isNotNull);
      expect(semantic?.positive, const Color(0xFF21BA45));
      expect(semantic?.negative, const Color(0xFFC10015));
      expect(semantic?.info, const Color(0xFF31CCEC));
      expect(semantic?.warning, const Color(0xFFF2C037));
    });

    test('dark theme uses #1D1D1D surface and web brand colors', () {
      final theme = AppTheme.dark();

      expect(theme.colorScheme.surface, const Color(0xFF1D1D1D));
      expect(theme.scaffoldBackgroundColor, const Color(0xFF1D1D1D));
      expect(theme.colorScheme.primary, const Color(0xFFF4623A));
      expect(theme.colorScheme.secondary, const Color(0xFF26A69A));
      expect(theme.colorScheme.tertiary, const Color(0xFF9C27B0));
      expect(theme.colorScheme.error, const Color(0xFFC10015));
    });
  });
}
