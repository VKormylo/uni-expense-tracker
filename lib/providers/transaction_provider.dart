import 'dart:async';
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../services/auth_service.dart';

class TransactionProvider with ChangeNotifier {
  final TransactionRepository _repository;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<Transaction>>? _transactionsSubscription;
  String? _currentUserId;

  TransactionProvider({TransactionRepository? repository})
    : _repository = repository ?? FirestoreTransactionRepository() {
    _initializeTransactions();
  }

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _initializeTransactions() {
    final user = AuthService.getCurrentUser();
    if (user != null) {
      _currentUserId = user.uid;
      _loadTransactions(user.uid);
    }
  }

  void _loadTransactions(String userId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _transactionsSubscription?.cancel();
    _transactionsSubscription = _repository
        .getTransactions(userId)
        .listen(
          (transactions) {
            _transactions = transactions;
            _isLoading = false;
            _error = null;
            notifyListeners();
          },
          onError: (error) {
            _error = 'Помилка завантаження транзакцій: ${error.toString()}';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  void updateUserId(String userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _loadTransactions(userId);
    }
  }

  List<Transaction> get recentTransactions {
    final sorted = List<Transaction>.from(_transactions);
    // Sort by date (most recent first), then by ID (newer transactions have higher IDs)
    sorted.sort((a, b) {
      final dateComparison = b.date.compareTo(a.date);
      if (dateComparison != 0) {
        return dateComparison;
      }

      return b.id.compareTo(a.id);
    });
    return sorted.take(10).toList();
  }

  double get totalIncome {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalWithdrawal {
    return _transactions
        .where((t) => t.type == TransactionType.withdrawal)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentBalance {
    return totalIncome - totalWithdrawal;
  }

  Future<void> addTransaction(Transaction transaction) async {
    if (_currentUserId == null) {
      _error = 'Користувач не автентифікований';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Переконатися, що userId відповідає поточному користувачу
      final transactionWithUserId = transaction.copyWith(
        userId: _currentUserId!,
      );
      await _repository.addTransaction(transactionWithUserId);
    } catch (e) {
      _error = 'Помилка додавання транзакції: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    if (_currentUserId == null) {
      _error = 'Користувач не автентифікований';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Переконатися, що userId не змінюється
      final transactionWithUserId = transaction.copyWith(
        userId: _currentUserId!,
      );
      await _repository.updateTransaction(transactionWithUserId);
    } catch (e) {
      _error = 'Помилка оновлення транзакції: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    if (_currentUserId == null) {
      _error = 'Користувач не автентифікований';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteTransaction(id);
    } catch (e) {
      _error = 'Помилка видалення транзакції: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshTransactions() async {
    if (_currentUserId == null) {
      final user = AuthService.getCurrentUser();
      if (user != null) {
        _currentUserId = user.uid;
        _loadTransactions(user.uid);
      } else {
        _error = 'Користувач не автентифікований';
        notifyListeners();
      }
      return;
    }

    _loadTransactions(_currentUserId!);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _transactionsSubscription?.cancel();
    super.dispose();
  }
}
