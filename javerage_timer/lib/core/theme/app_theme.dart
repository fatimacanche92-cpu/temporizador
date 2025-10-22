import 'package:flutter/material.dart';

/// The `AppTheme` class in Dart defines a method to retrieve a theme with Material3 design and a custom
/// color scheme.
class AppTheme {
  ThemeData getTheme({Color? seedColor}) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor ?? const Color.fromRGBO(72, 74, 126, 1),
        ),
      );
}
