import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String? description;
  final TransactionType type;
  final Color categoryColor;
  final IconData categoryIcon;

  Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.description,
    required this.type,
    required this.categoryColor,
    required this.categoryIcon,
  });

  String get formattedAmount {
    final sign = type == TransactionType.income ? '+' : '-';
    return '$sign₴${amount.toStringAsFixed(0)}';
  }

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Transaction copyWith({
    String? id,
    String? title,
    String? category,
    double? amount,
    DateTime? date,
    String? description,
    TransactionType? type,
    Color? categoryColor,
    IconData? categoryIcon,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      type: type ?? this.type,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
    );
  }
}

enum TransactionType { income, withdrawal }
