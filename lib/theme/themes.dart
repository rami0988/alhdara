import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: Colors.white,
  primaryColor: Color(0xFF00B9AD), // Example primary color
  textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.black)),

  //
  textButtonTheme: TextButtonThemeData(style: sharedTextButtonStyle),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: sharedElevatedButtonStyle,
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: sharedOutlinedButtonStyle,
  ),

  // Define custom colors here for the light theme
  colorScheme: ColorScheme.light(
    primary: Color(0xFF00B9AD), // Your main color
    secondary: Color(0xFFFACD02), // Another custom color
  ),
  // Define custom properties using extensions for light theme
  extensions: <ThemeExtension<dynamic>>[
    CustomThemeExtension(
      productWidgetColor: Color(
        0xFF5D7B85,
      ), // Custom color for product widget in light theme
    ),
  ],
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: Colors.black,
  primaryColor: Color(0xFFFACD02), // example primary color
  textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.white)),

  textButtonTheme: TextButtonThemeData(style: sharedTextButtonStyle),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: sharedElevatedButtonStyle,
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: sharedOutlinedButtonStyle,
  ),

  // Define custom colors here
  colorScheme: ColorScheme.dark(
    primary: Color(0xFFFACD02), // Your main color
    secondary: Color(0xFF00B9AD), // Another custom color
  ),
  // You can define custom properties using extensions
  extensions: <ThemeExtension<dynamic>>[
    CustomThemeExtension(
      productWidgetColor: Color(0xD25D7B85),
    ),
  ],
);

final ButtonStyle sharedTextButtonStyle = TextButton.styleFrom(
  foregroundColor: Colors.black, // <-- text color
);

final ButtonStyle sharedElevatedButtonStyle = ElevatedButton.styleFrom(
  foregroundColor: Colors.white, // <-- text color
  backgroundColor: Color(0xFF00B9AD), // <-- button background color
);

final ButtonStyle sharedOutlinedButtonStyle = OutlinedButton.styleFrom(
  foregroundColor: Colors.black, // <-- text color
);

// Define a custom theme extension class for adding custom properties
class CustomThemeExtension extends ThemeExtension<CustomThemeExtension> {
  final Color productWidgetColor;

  const CustomThemeExtension({required this.productWidgetColor});

  @override
  CustomThemeExtension copyWith({Color? productWidgetColor}) {
    return CustomThemeExtension(
      productWidgetColor: productWidgetColor ?? this.productWidgetColor,
    );
  }

  @override
  CustomThemeExtension lerp(CustomThemeExtension? other, double t) {
    if (other == null) return this;
    return CustomThemeExtension(
      productWidgetColor:
          Color.lerp(this.productWidgetColor, other.productWidgetColor, t)!,
    );
  }
}
