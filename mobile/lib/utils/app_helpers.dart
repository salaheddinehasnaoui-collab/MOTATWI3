import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppHelpers {
  AppHelpers._();

  // Show success message.
  static void showSuccess(
    BuildContext context,
    String message,
  ) {
    _showSnackBar(
      context,
      message,
      Colors.green,
    );
  }

  // Show error message.
  static void showError(
    BuildContext context,
    String message,
  ) {
    _showSnackBar(
      context,
      message,
      Colors.red,
    );
  }

  // Show normal information.
  static void showInfo(
    BuildContext context,
    String message,
  ) {
    _showSnackBar(
      context,
      message,
      Colors.blue,
    );
  }

  static void _showSnackBar(
    BuildContext context,
    String message,
    Color color,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // Hide keyboard.
  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  // Copy text.
  static Future<void> copyText(String value) async {
    await Clipboard.setData(
      ClipboardData(text: value),
    );
  }

  // Safe integer conversion.
  static int? toInt(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    return int.tryParse(value.toString());
  }

  // Safe double conversion.
  static double? toDouble(dynamic value) {
    if (value == null) return null;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString());
  }

  // Safe string conversion.
  static String safeString(
    dynamic value, {
    String defaultValue = '',
  }) {
    if (value == null) return defaultValue;

    return value.toString();
  }

  // Check if screen is mobile.
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  // Check if screen is tablet.
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return width >= 600 && width < 1024;
  }

  // Check if screen is desktop.
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  // Get screen width.
  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  // Get screen height.
  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  // Navigate to another screen.
  static Future<T?> navigateTo<T>(
    BuildContext context,
    Widget screen,
  ) {
    return Navigator.push<T>(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  // Replace current screen.
  static Future<T?> replaceScreen<T>(
    BuildContext context,
    Widget screen,
  ) {
    return Navigator.pushReplacement<T, dynamic>(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  // Go back safely.
  static void goBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }
}