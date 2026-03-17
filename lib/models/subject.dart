import 'package:flutter/material.dart';

class Subject {
  final String id;
  final String name;
  final String jsonFile;
  final IconData icon;
  final Color color;

  const Subject({
    required this.id,
    required this.name,
    required this.jsonFile,
    required this.icon,
    required this.color,
  });
}