import 'package:flutter/material.dart';

class OnboardingModel {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;

  const OnboardingModel({
    required this.title,
    required this.description,
    required this.icon,
    this.iconColor = const Color(0xFF674AEF),
    this.backgroundColor = const Color(0xFF674AEF),
  });

  /// Parse from API / JSON
  factory OnboardingModel.fromJson(Map<String, dynamic> json) {
    return OnboardingModel(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      icon: _iconFromString(json['icon'] ?? 'search'),
      iconColor: _colorFromHex(json['iconColor'] ?? '#674AEF'),
      backgroundColor: _colorFromHex(json['backgroundColor'] ?? '#674AEF'),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'icon': _iconToString(icon),
        'iconColor': _colorToHex(iconColor),
        'backgroundColor': _colorToHex(backgroundColor),
      };

  // 🔧 Helpers — map string ↔ IconData / Color
  static IconData _iconFromString(String name) {
    const map = {
      'search': Icons.search,
      'person': Icons.person,
      'rocket': Icons.rocket_launch,
      'work': Icons.work_outline_rounded,
      'briefcase': Icons.business_center,
      'apply': Icons.send,
    };
    return map[name] ?? Icons.search;
  }

  static String _iconToString(IconData icon) {
    if (icon == Icons.person) return 'person';
    if (icon == Icons.rocket_launch) return 'rocket';
    if (icon == Icons.work_outline_rounded) return 'work';
    if (icon == Icons.business_center) return 'briefcase';
    if (icon == Icons.send) return 'apply';
    return 'search';
  }

  static Color _colorFromHex(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  static String _colorToHex(Color c) =>
      '#${c.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}