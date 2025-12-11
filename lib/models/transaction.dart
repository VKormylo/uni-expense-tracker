import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String userId;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String? description;
  final TransactionType type;
  final Color categoryColor;
  final IconData categoryIcon;
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.description,
    required this.type,
    required this.categoryColor,
    required this.categoryIcon,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  String get formattedAmount {
    final sign = type == TransactionType.income ? '+' : '-';
    return '$sign₴${amount.toStringAsFixed(0)}';
  }

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Transaction copyWith({
    String? id,
    String? userId,
    String? title,
    String? category,
    double? amount,
    DateTime? date,
    String? description,
    TransactionType? type,
    Color? categoryColor,
    IconData? categoryIcon,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      type: type ?? this.type,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Конвертація Color в ARGB int
  static int _colorToInt(Color color) {
    return color.value;
  }

  // Відновлення Color з ARGB int
  static Color _intToColor(int value) {
    return Color(value);
  }

  // Конвертація IconData в codePoint
  static int _iconToInt(IconData icon) {
    return icon.codePoint;
  }

  // Відновлення IconData з codePoint
  static IconData _intToIcon(
    int codePoint, {
    String? fontFamily,
    String? fontPackage,
  }) {
    return IconData(
      codePoint,
      fontFamily: fontFamily ?? 'MaterialIcons',
      fontPackage: fontPackage,
    );
  }

  // Конвертація Transaction в Map для Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'category': category,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'description': description,
      'type': type.name,
      'categoryColorValue': _colorToInt(categoryColor),
      'categoryIconCodePoint': _iconToInt(categoryIcon),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Створення Transaction з Map з Firestore
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      userId: map['userId'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      description: map['description'] as String?,
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.withdrawal,
      ),
      categoryColor: _intToColor(map['categoryColorValue'] as int),
      categoryIcon: _intToIcon(map['categoryIconCodePoint'] as int),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Створення Transaction з Firestore DocumentSnapshot
  factory Transaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction.fromMap(data);
  }
}

enum TransactionType { income, withdrawal }
