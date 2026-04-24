import 'package:flutter/material.dart';

class ColorManager {
  // PRIMARY BRAND COLORS
  // static const Color blue = Color.fromARGB(255, 0, 202, 189);         // fully opaque
  static const Color blue = Color(0xFF00B9AD);

  static const Color yellow = Color(0xFFFACD02); // fully opaque
  static const Color greyTransparent = Color(0xD25D7B85); // semi-transparent

  // Common base colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF5F5F5);
  static const Color black = Color(0xFF000000);

  // App primary theme colors
  static const Color primary = blue;
  static const Color secondary = yellow;

  // Shades of grey
  static final Color darkGrey = HexColor.fromHex("#525252");
  static final Color grey = HexColor.fromHex("#737477");
  static final Color lightGrey = HexColor.fromHex("#9E9E9E");
  static final Color grey1 = HexColor.fromHex("#707070");
  static final Color grey2 = HexColor.fromHex("#797979");

  // Status colors
  static const Color error = Color(0xffe61f34);
  static const Color success = Color(0xff5cb85c);
  static const Color pending = Color(0xffffc14e);
}

extension HexColor on Color {
  static Color fromHex(String hexColorString) {
    hexColorString = hexColorString.replaceAll('#', '');
    if (hexColorString.length == 6) {
      hexColorString = "FF$hexColorString";
    }
    return Color(int.parse(hexColorString, radix: 16));
  }
}
