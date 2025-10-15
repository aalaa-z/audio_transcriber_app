import 'package:flutter/material.dart';

class SnackbarUtil {
  static Future<void> show(BuildContext context, String message) async {
    await ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
