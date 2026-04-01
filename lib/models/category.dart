import 'package:flutter/material.dart';

class TaskCategory {
  String id;
  String name;
  Color color;
  bool isDefault;

  TaskCategory({
    required this.id,
    required this.name,
    required this.color,
    this.isDefault = false,
  });
}
