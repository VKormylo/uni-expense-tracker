import 'package:flutter/material.dart';
import '../widgets/transaction_item.dart';
import '../widgets/bottom_nav_bar.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Summary cards (Income / Expense)
              Row(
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
                        children: const [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: Color(0xFF00C950),
                            child: Icon(
                              Icons.arrow_upward,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Доходи',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF008236),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  '₴28 000',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF016630),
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
                        border: Border.all(color: Color(0xFFFFC9C9)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: const [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: Color(0xFFFB2C36),
                            child: Icon(
                              Icons.arrow_downward,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Витрати',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFC10007),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  '₴6 000',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF9F0712),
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
              ),

              const SizedBox(height: 12),

              // Search + Filters
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                height: 36,
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Пошук операцій...',
                    hintStyle: TextStyle(
                      color: Color(0xFF717182),
                      fontSize: 16,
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
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFECECF0),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(3.5),
                child: Row(
                  children: [
                    _FilterPill(label: 'Всі', isActive: true),
                    _FilterPill(label: 'Доходи'),
                    _FilterPill(label: 'Витрати'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // List
              Expanded(
                child: ListView(
                  children: const [
                    _HistorySection(
                      dateLabel: '15 січня 2024 р.',
                      items: [
                        TransactionItem(
                          title: 'Покупки в супермаркеті',
                          category: 'Продукти',
                          amount: '-₴450',
                          date: '15.01.2024',
                          iconColor: Color(0xFFFB2C36),
                          icon: Icons.shopping_cart,
                        ),
                        TransactionItem(
                          title: 'Щомісячна зарплата',
                          category: 'Зарплата',
                          amount: '+₴25 000',
                          date: '15.01.2024',
                          iconColor: Color(0xFF00C950),
                          icon: Icons.account_balance_wallet,
                        ),
                      ],
                    ),
                    _HistorySection(
                      dateLabel: '14 січня 2024 р.',
                      items: [
                        TransactionItem(
                          title: 'Проїзд в автобусі',
                          category: 'Транспорт',
                          amount: '-₴1 200',
                          date: '14.01.2024',
                          iconColor: Color(0xFF2B7FFF),
                          icon: Icons.directions_bus,
                        ),
                        TransactionItem(
                          title: 'Кінотеатр',
                          category: 'Розваги',
                          amount: '-₴850',
                          date: '14.01.2024',
                          iconColor: Color(0xFFAD46FF),
                          icon: Icons.movie,
                        ),
                      ],
                    ),
                    _HistorySection(
                      dateLabel: '13 січня 2024 р.',
                      items: [
                        TransactionItem(
                          title: 'Обід в кафе',
                          category: 'Кафе/Ресторани',
                          amount: '-₴320',
                          date: '13.01.2024',
                          iconColor: Color(0xFFFF6900),
                          icon: Icons.lunch_dining,
                        ),
                      ],
                    ),
                  ],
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
        onCenterTap: () {},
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
    return Expanded(
      child: Container(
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
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

Widget _navItem(
  BuildContext context,
  IconData icon,
  String label,
  int index, {
  bool isSelected = false,
  bool isCenter = false,
}) {
  if (isCenter) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Color(0xFF030213),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.add, color: Colors.white, size: 20),
    );
  }
  return GestureDetector(
    onTap: () {
      if (index == 0) {
        Navigator.pop(context);
      }
    },
    behavior: HitTestBehavior.opaque,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isSelected ? const Color(0xFF030213) : const Color(0xFF6A7282),
          size: 20,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isSelected
                ? const Color(0xFF030213)
                : const Color(0xFF6A7282),
          ),
        ),
      ],
    ),
  );
}

class _HistorySection extends StatelessWidget {
  final String dateLabel;
  final List<TransactionItem> items;
  const _HistorySection({required this.dateLabel, required this.items});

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
                style: const TextStyle(fontSize: 16, color: Color(0xFF364153)),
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
          child: Column(children: items),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
