import 'package:flutter/material.dart';

class TextStyles {
  // AppBar
  static const TextStyle appBarTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  // Headers
  static const TextStyle headline1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );

  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );

  // Body Text
  static const TextStyle bodyText = TextStyle(
    fontSize: 16,
    color: Colors.black87,
    height: 1.5,
  );

  // Buttons
  static const TextStyle buttonText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  // Custom Text untuk Poin
  static TextStyle pointDisplay(BuildContext context) {
    return TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: Theme.of(context).primaryColor,
    );
  }

  // Text Form Field
  static const TextStyle inputText = TextStyle(
    fontSize: 16,
    color: Colors.black87,
  );

  static const InputDecoration textFieldDecoration = InputDecoration(
    contentPadding: EdgeInsets.all(16),
    border: OutlineInputBorder(),
    filled: true,
    fillColor: Colors.white,
  );
}