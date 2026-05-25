import 'package:flutter/material.dart';

class ExpenseCategory {
  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

const expenseCategories = <ExpenseCategory>[
  ExpenseCategory(
    name: 'Food',
    icon: Icons.restaurant,
    color: Color(0xFF10B981),
  ),
  ExpenseCategory(
    name: 'Travel',
    icon: Icons.flight_takeoff,
    color: Color(0xFF2563EB),
  ),
  ExpenseCategory(
    name: 'Shopping',
    icon: Icons.shopping_bag,
    color: Color(0xFFEC4899),
  ),
  ExpenseCategory(
    name: 'Bills',
    icon: Icons.receipt_long,
    color: Color(0xFFF59E0B),
  ),
  ExpenseCategory(
    name: 'Health',
    icon: Icons.favorite,
    color: Color(0xFFEF4444),
  ),
  ExpenseCategory(
    name: 'Entertainment',
    icon: Icons.movie,
    color: Color(0xFF8B5CF6),
  ),
  ExpenseCategory(
    name: 'Education',
    icon: Icons.school,
    color: Color(0xFF06B6D4),
  ),
  ExpenseCategory(
    name: 'Investment',
    icon: Icons.trending_up,
    color: Color(0xFF14B8A6),
  ),
  ExpenseCategory(
    name: 'Recharge',
    icon: Icons.phone_android,
    color: Color(0xFF84CC16),
  ),
  ExpenseCategory(
    name: 'Rent',
    icon: Icons.home_work,
    color: Color(0xFF64748B),
  ),
];

ExpenseCategory categoryByName(String name) {
  return expenseCategories.firstWhere(
    (category) => category.name == name,
    orElse: () => expenseCategories.first,
  );
}
