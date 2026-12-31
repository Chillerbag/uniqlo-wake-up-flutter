import 'package:material_ui/material_ui.dart';

import 'dart:math';

class Style {
  late Color todaysColor;
  late Color secondaryColor;

  Style._internal() {
    final colors = appColors[Random().nextInt(appColors.length)];
    todaysColor = colors.$1;
    secondaryColor = colors.$2;
  }

  static final Style _instance = Style._internal();

  factory Style() {
    return _instance;
  }

  static final List<(Color, Color)> appColors = [
    (const Color(0xFFD9D92B), const Color(0xFF777415)), // yellowy
    (const Color(0xFFa5ec5e), const Color(0xFF81c149)), // greeny
    (const Color(0xFF9bcdfe), const Color(0xFF4c667f)), //bluey
    (const Color(0xFFfe8c8c), const Color(0xFFd28084)), // peachy
    (const Color(0xFFfe8fd4), const Color(0xFFcb70a9)), // pinky
    (const Color(0xFFb278f3), const Color(0xFF5d4384)), // purply
  ];

  // standard text, roboto light. May need to be condensed
  static final TextStyle bodyBackgroundText = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'Roboto_Condensed',
    fontWeight: FontWeight(300),
  );

  static final TextStyle titleBackgroundText = TextStyle(
    color: Colors.white,
    fontSize: 64,
    fontFamily: 'Roboto',
    fontWeight: FontWeight(700),
  );

  static final TextStyle largerBackgroundText = TextStyle(
    color: Colors.white,
    fontSize: 32,
    fontFamily: 'Roboto_Condensed',
    fontWeight: FontWeight(700),
  );

  static final TextStyle smallerBackgroundText = TextStyle(
    color: Colors.white,
    fontSize: 28,
    fontFamily: 'Roboto_Condensed',
    fontWeight: FontWeight(700),
  );
  // not static since relies on the days color
  TextStyle get buttonInvertedText => TextStyle(
    color: todaysColor,
    fontSize: 24,
    fontFamily: 'Roboto',
    fontWeight: FontWeight(300),
  );

  TextTheme get appTextTheme => TextTheme(
    titleLarge: titleBackgroundText,
    titleMedium: largerBackgroundText,
    titleSmall: smallerBackgroundText,
    bodyMedium: bodyBackgroundText,
    labelMedium: buttonInvertedText,
    bodyLarge: inputText,
  );

  TextStyle get inputText => TextStyle(
    color: todaysColor,
    fontSize: 24,
    fontFamily: 'Roboto',
    fontWeight: FontWeight(300),
  );

  ThemeData get themeData {
    return ThemeData(
      primaryColor: todaysColor,
      textTheme: appTextTheme,
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.all(Radius.circular(4)),
          ),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: todaysColor,
        selectionHandleColor: todaysColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: inputText.copyWith(color: Colors.black38),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: todaysColor, width: 2),
        ),
      ),
    );
  }
}
