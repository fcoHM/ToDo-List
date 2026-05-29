import 'package:flutter/material.dart';

const String kBaseUrl = 'http://10.0.2.2:8000/api/tasks/';

// Priority labels
const Map<int, String> kPriorityLabels = {
  1: 'Alta',
  2: 'Media',
  3: 'Baja',
};

// Priority colors
const Map<int, Color> kPriorityColors = {
  1: Color(0xFFEF5350), // Red — Alta
  2: Color(0xFFFFC107), // Amber — Media
  3: Color(0xFF66BB6A), // Green — Baja
};

// Priority dark background colors (for badges/chips)
const Map<int, Color> kPriorityBgColors = {
  1: Color(0x33EF5350),
  2: Color(0x33FFC107),
  3: Color(0x3366BB6A),
};
