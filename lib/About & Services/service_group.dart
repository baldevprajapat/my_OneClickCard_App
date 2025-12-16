import 'package:flutter/material.dart';

class ServiceGroup {
  final TextEditingController headingController = TextEditingController();
  final TextEditingController itemsController = TextEditingController();

  void dispose() {
    headingController.dispose();
    itemsController.dispose();
  }
}