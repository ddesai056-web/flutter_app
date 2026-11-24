import 'package:flutter/material.dart';
import 'colorsresource.dart';

class ThemeResource {
  static ThemeData theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: ColorsResource.background,
    primaryColor: ColorsResource.primary,

    appBarTheme: const AppBarTheme(
      backgroundColor: ColorsResource.white,
      foregroundColor: ColorsResource.textDark,
      elevation: 0,
    ),

    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: ColorsResource.white,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(8),
        ),
        borderSide: BorderSide(
          color: ColorsResource.border,
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(8),
        ),
        borderSide: BorderSide(
          color: ColorsResource.border,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(8),
        ),
        borderSide: BorderSide(
          color: ColorsResource.primary,
        ),
      ),

      hintStyle: TextStyle(
        color: ColorsResource.textLight,
      ),
    ),
  );
}