import 'package:flutter/material.dart';

class AboutGroup {
  final TextEditingController headingController = TextEditingController();
  final TextEditingController contentController = TextEditingController();

  void dispose() {
    headingController.dispose();
    contentController.dispose();
  }
}