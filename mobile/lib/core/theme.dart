import 'package:flutter/material.dart';

ThemeData appTheme(Brightness brightness) => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF12708A), brightness: brightness),
    );
