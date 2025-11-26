import 'package:flutter/material.dart';

extension ShowSnackbar on BuildContext {  
  void showSnackbar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(message)));
  }
}

// convert extensions snackbar to fluent ui
extension ShowSnackbarUI on BuildContext {
  void showSnackbar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(message)));
  }
}