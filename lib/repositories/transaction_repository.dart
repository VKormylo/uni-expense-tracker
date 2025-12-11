import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import '../models/transaction.dart';

abstract class TransactionRepository {
  /// Отримати Stream транзакцій користувача
  /// Повертає Stream, який автоматично оновлюється при змінах в Firestore
  Stream<List<Transaction>> getTransactions(String userId);

  Future<void> addTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(String id);
}

class FirestoreTransactionRepository implements TransactionRepository {
  final FirebaseFirestore _firestore;
  static const String _collectionName = 'transactions';

  FirestoreTransactionRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<Transaction>> getTransactions(String userId) {
    return _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Transaction.fromFirestore(doc))
              .toList();
        });
  }

  @override
  Future<void> addTransaction(Transaction transaction) async {
    try {
      final now = DateTime.now();
      final transactionWithTimestamps = transaction.copyWith(
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(_collectionName)
          .doc(transaction.id)
          .set(transactionWithTimestamps.toMap());
    } catch (e) {
      throw Exception('Помилка додавання транзакції: $e');
    }
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    try {
      final updatedTransaction = transaction.copyWith(
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(_collectionName)
          .doc(transaction.id)
          .update(updatedTransaction.toMap());
    } catch (e) {
      throw Exception('Помилка оновлення транзакції: $e');
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      await _firestore.collection(_collectionName).doc(id).delete();
    } catch (e) {
      throw Exception('Помилка видалення транзакції: $e');
    }
  }
}
