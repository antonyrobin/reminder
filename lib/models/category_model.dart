import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final int colorValue;
  final IconData iconData;
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconData,
    this.isDefault = false,
  });

  Color get color => Color(colorValue);

  static List<CategoryModel> get defaultCategories => [
        const CategoryModel(
          id: 'cat_work',
          name: 'Work & Office',
          colorValue: 0xFF4F46E5, // Indigo
          iconData: Icons.work_outline,
          isDefault: true,
        ),
        const CategoryModel(
          id: 'cat_personal',
          name: 'Personal Life',
          colorValue: 0xFFEC4899, // Pink
          iconData: Icons.person_outline,
          isDefault: true,
        ),
        const CategoryModel(
          id: 'cat_health',
          name: 'Health & Fitness',
          colorValue: 0xFF10B981, // Emerald
          iconData: Icons.favorite_outline,
          isDefault: true,
        ),
        const CategoryModel(
          id: 'cat_finance',
          name: 'Finance & Bills',
          colorValue: 0xFFF59E0B, // Amber
          iconData: Icons.account_balance_wallet_outlined,
          isDefault: true,
        ),
        const CategoryModel(
          id: 'cat_education',
          name: 'Learning & Growth',
          colorValue: 0xFF8B5CF6, // Purple
          iconData: Icons.school_outlined,
          isDefault: true,
        ),
      ];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'iconCodePoint': iconData.codePoint,
      'isDefault': isDefault,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      iconData: IconData(json['iconCodePoint'] as int, fontFamily: 'MaterialIcons'),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
