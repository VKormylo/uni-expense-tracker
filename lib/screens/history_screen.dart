import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/transaction_item.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/transaction_details_modal.dart';
import '../widgets/add_transaction_modal.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilter = 0; // 0 = All, 1 = Income, 2 = Withdrawal

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Transaction> _getFilteredTransactions(
    List<Transaction> transactions,
    String searchQuery,
  ) {
    var filtered = transactions;

    // Filter by type
    if (_selectedFilter == 1) {
      // Income only
      filtered = filtered
          .where((t) => t.type == TransactionType.income)
          .toList();
    } else if (_selectedFilter == 2) {
      // Withdrawal only
      filtered = filtered
          .where((t) => t.type == TransactionType.withdrawal)
          .toList();
    }

    // Filter by search query
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((transaction) {
        return transaction.title.toLowerCase().contains(query) ||
            transaction.category.toLowerCase().contains(query) ||
            (transaction.description != null &&
                transaction.description!.toLowerCase().contains(query));
      }).toList();
    }

    // Sort by date (most recent first)
    filtered.sort((a, b) {
      final dateComparison = b.date.compareTo(a.date);
      if (dateComparison != 0) {
        return dateComparison;
      }
      return b.id.compareTo(a.id);
    });

    return filtered;
  }

  Map<String, List<Transaction>> _groupTransactionsByDate(
    List<Transaction> transactions,
  ) {
    final Map<String, List<Transaction>> grouped = {};

    for (final transaction in transactions) {
      final dateKey = _formatDateKey(transaction.date);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(transaction);
    }

    return grouped;
  }

  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateLabel(DateTime date) {
    final months = [
      'січня',
      'лютого',
      'березня',
      'квітня',
      'травня',
      'червня',
      'липня',
      'серпня',
      'вересня',
      'жовтня',
      'листопада',
      'грудня',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year} р.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: const [
                  SizedBox(width: 8),
                  Text(
                    'Історія операцій',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF101828),
                      fontFamily: 'Rubik',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Summary cards (Income / Expense)
              Consumer<TransactionProvider>(
                builder: (context, provider, child) {
                  return Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 86,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFFFF5),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFB9F8CF)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 10,
                                backgroundColor: Color(0xFF00C950),
                                child: Icon(
                                  Icons.arrow_upward,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Доходи',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF008236),
                                        fontFamily: 'Rubik',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '₴${provider.totalIncome.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF016630),
                                        fontFamily: 'Rubik',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          height: 86,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFFC9C9)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 10,
                                backgroundColor: Color(0xFFFB2C36),
                                child: Icon(
                                  Icons.arrow_downward,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Витрати',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFFC10007),
                                        fontFamily: 'Rubik',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '₴${provider.totalWithdrawal.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF9F0712),
                                        fontFamily: 'Rubik',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 12),

              // Search
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                height: 36,
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      // Trigger rebuild to update filtered results
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'Пошук операцій...',
                    hintStyle: TextStyle(
                      color: Color(0xFF717182),
                      fontSize: 16,
                      fontFamily: 'Rubik',
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: Color(0xFF717182),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Filters
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFECECF0),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(3.5),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilter = 0;
                          });
                        },
                        child: _FilterPill(
                          label: 'Всі',
                          isActive: _selectedFilter == 0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilter = 1;
                          });
                        },
                        child: _FilterPill(
                          label: 'Доходи',
                          isActive: _selectedFilter == 1,
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilter = 2;
                          });
                        },
                        child: _FilterPill(
                          label: 'Витрати',
                          isActive: _selectedFilter == 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // List
              Expanded(
                child: Consumer<TransactionProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.transactions.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.error != null &&
                        provider.transactions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              provider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () => provider.refreshTransactions(),
                              child: const Text('Спробувати знову'),
                            ),
                          ],
                        ),
                      );
                    }

                    final filteredTransactions = _getFilteredTransactions(
                      provider.transactions,
                      _searchController.text,
                    );

                    if (filteredTransactions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isNotEmpty
                                  ? 'Нічого не знайдено'
                                  : 'Немає транзакцій',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                                fontFamily: 'Rubik',
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final groupedTransactions = _groupTransactionsByDate(
                      filteredTransactions,
                    );
                    final sortedDates = groupedTransactions.keys.toList()
                      ..sort((a, b) => b.compareTo(a)); // Most recent first

                    return ListView.builder(
                      itemCount: sortedDates.length,
                      itemBuilder: (context, index) {
                        final dateKey = sortedDates[index];
                        final date = DateTime.parse(dateKey);
                        final transactions = groupedTransactions[dateKey]!;

                        return _HistorySection(
                          dateLabel: _formatDateLabel(date),
                          transactions: transactions,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          }
        },
        onCenterTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AddTransactionModal(),
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isActive;
  const _FilterPill({required this.label, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 29,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          color: const Color(0xFF101828),
          fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
          fontFamily: 'Rubik',
        ),
      ),
    );
  }
}

class _HistorySection extends StatelessWidget {
  final String dateLabel;
  final List<Transaction> transactions;
  const _HistorySection({required this.dateLabel, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.calendar_today,
              size: 16,
              color: Color(0xFF364153),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF364153),
                  fontFamily: 'Rubik',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: transactions
                .map(
                  (transaction) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) =>
                              TransactionDetailsModal(transaction: transaction),
                        );
                      },
                      child: TransactionItem(
                        title: transaction.title,
                        category: transaction.category,
                        amount: transaction.formattedAmount,
                        date: transaction.formattedDate,
                        iconColor: transaction.categoryColor,
                        icon: transaction.categoryIcon,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
