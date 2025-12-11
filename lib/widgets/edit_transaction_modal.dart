import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class _NumberTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.isEmpty) {
      return newValue;
    }

    // Pattern: allows digits, optional decimal point, and up to 2 decimal places
    final regex = RegExp(r'^\d*\.?\d{0,2}$');

    // Count decimal points to ensure only one
    final decimalCount = '.'.allMatches(text).length;

    if (regex.hasMatch(text) && decimalCount <= 1) {
      return newValue;
    }

    // If not valid, return old value
    return oldValue;
  }
}

class EditTransactionModal extends StatefulWidget {
  final Transaction transaction;

  const EditTransactionModal({super.key, required this.transaction});

  @override
  State<EditTransactionModal> createState() => _EditTransactionModalState();
}

class _EditTransactionModalState extends State<EditTransactionModal> {
  late int _selectedTransactionType;
  String? _selectedCategory;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  final List<Map<String, dynamic>> _withdrawalCategories = [
    {
      'name': 'Продукти',
      'icon': Icons.shopping_cart,
      'color': const Color(0xFFFB2C36),
    },
    {
      'name': 'Транспорт',
      'icon': Icons.directions_bus,
      'color': const Color(0xFF2B7FFF),
    },
    {'name': 'Житло', 'icon': Icons.home, 'color': const Color(0xFF00C950)},
    {
      'name': "Здоров'я",
      'icon': Icons.favorite,
      'color': const Color(0xFFF6339A),
    },
    {
      'name': 'Розваги',
      'icon': Icons.sports_esports,
      'color': const Color(0xFFAD46FF),
    },
    {
      'name': 'Кафе/Ресторани',
      'icon': Icons.restaurant,
      'color': const Color(0xFFFF6900),
    },
  ];

  final List<Map<String, dynamic>> _incomeCategories = [
    {'name': 'Зарплата', 'icon': Icons.work, 'color': const Color(0xFF00A63E)},
    {
      'name': 'Бонуси',
      'icon': Icons.card_giftcard,
      'color': const Color(0xFF155DFC),
    },
    {'name': 'Фріланс', 'icon': Icons.laptop, 'color': const Color(0xFF9810FA)},
  ];

  List<Map<String, dynamic>> get _categories {
    return _selectedTransactionType == 0
        ? _withdrawalCategories
        : _incomeCategories;
  }

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _selectedTransactionType = transaction.type == TransactionType.income
        ? 1
        : 0;
    _selectedCategory = transaction.category;
    _amountController.text = transaction.amount.toStringAsFixed(2);
    _descriptionController.text = transaction.description ?? '';
    _dateController.text =
        '${transaction.date.day.toString().padLeft(2, '0')}.${transaction.date.month.toString().padLeft(2, '0')}.${transaction.date.year}';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _updateTransaction(
    BuildContext context,
    TransactionProvider provider,
  ) async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Будь ласка, введіть коректну суму'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check if withdrawal exceeds current balance (excluding current transaction amount)
    if (_selectedTransactionType == 0) {
      final currentBalanceWithTransaction =
          provider.currentBalance +
          (widget.transaction.type == TransactionType.withdrawal
              ? widget.transaction.amount
              : -widget.transaction.amount);
      if (amount > currentBalanceWithTransaction) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Недостатньо коштів! Доступно: ₴${currentBalanceWithTransaction.toStringAsFixed(0)}',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Будь ласка, оберіть категорію'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Parse date
    final dateParts = _dateController.text.split('.');
    if (dateParts.length != 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Будь ласка, оберіть коректну дату'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final date = DateTime(
      int.parse(dateParts[2]),
      int.parse(dateParts[1]),
      int.parse(dateParts[0]),
    );

    // Find selected category details
    final selectedCategoryData = _categories.firstWhere(
      (cat) => cat['name'] == _selectedCategory,
    );

    final updatedTransaction = widget.transaction.copyWith(
      title: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : _selectedCategory!,
      category: _selectedCategory!,
      amount: amount,
      date: date,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      type: _selectedTransactionType == 0
          ? TransactionType.withdrawal
          : TransactionType.income,
      categoryColor: selectedCategoryData['color'] as Color,
      categoryIcon: selectedCategoryData['icon'] as IconData,
    );

    await provider.updateTransaction(updatedTransaction);

    if (context.mounted) {
      if (provider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error!), backgroundColor: Colors.red),
        );
      } else {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Транзакцію успішно оновлено'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(14),
          topRight: Radius.circular(14),
        ),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 25, 25, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Редагувати операцію',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF101828),
                    fontFamily: 'Rubik',
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Color(0xFF101828),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 42),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Transaction Type Selector
                  Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECECF0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTransactionType = 0;
                                _selectedCategory = null;
                              });
                            },
                            child: Container(
                              height: 29,
                              margin: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                color: _selectedTransactionType == 0
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.arrow_downward,
                                    size: 16,
                                    color: Color(0xFF101828),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Витрата',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: _selectedTransactionType == 0
                                          ? const Color(0xFF101828)
                                          : const Color(0xFF717182),
                                      fontFamily: 'Rubik',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTransactionType = 1;
                                _selectedCategory = null;
                              });
                            },
                            child: Container(
                              height: 29,
                              margin: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                color: _selectedTransactionType == 1
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.arrow_upward,
                                    size: 16,
                                    color: Color(0xFF101828),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Дохід',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: _selectedTransactionType == 1
                                          ? const Color(0xFF101828)
                                          : const Color(0xFF717182),
                                      fontFamily: 'Rubik',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Amount Input
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Сума',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF101828),
                          fontFamily: 'Rubik',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [_NumberTextInputFormatter()],
                          textAlignVertical: TextAlignVertical.center,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFF101828),
                            fontFamily: 'Rubik',
                            height: 1.0,
                          ),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            hintStyle: const TextStyle(
                              fontSize: 18,
                              color: Color(0xFF717182),
                              fontFamily: 'Rubik',
                              height: 1.0,
                            ),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Align(
                                widthFactor: 1.0,
                                alignment: Alignment.centerLeft,
                                child: const Text(
                                  '₴',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF6A7282),
                                    fontFamily: 'Rubik',
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 32,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 0,
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Category Selection
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Категорія',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF101828),
                          fontFamily: 'Rubik',
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.6,
                            ),
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final isSelected =
                              _selectedCategory == category['name'];

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCategory = category['name'] as String;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF030213)
                                      : const Color(0xFFE5E7EB),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: category['color'] as Color,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      category['icon'] as IconData,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    category['name'] as String,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF101828),
                                      fontFamily: 'Rubik',
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Description Input
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Опис (необов'язково)",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF101828),
                          fontFamily: 'Rubik',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextField(
                          controller: _descriptionController,
                          maxLines: 3,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          textAlignVertical: TextAlignVertical.top,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF101828),
                            fontFamily: 'Rubik',
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Додайте опис операції...',
                            hintStyle: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF717182),
                              fontFamily: 'Rubik',
                              height: 1.5,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Date Input
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Дата',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF101828),
                          fontFamily: 'Rubik',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: TextField(
                          controller: _dateController,
                          readOnly: true,
                          textAlignVertical: TextAlignVertical.center,
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: widget.transaction.date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              locale: const Locale('uk', 'UA'),
                            );
                            if (picked != null) {
                              setState(() {
                                _dateController.text =
                                    '${picked.day.toString().padLeft(2, '0')}.${picked.month.toString().padLeft(2, '0')}.${picked.year}';
                              });
                            }
                          },
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF101828),
                            fontFamily: 'Rubik',
                            height: 1.0,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Оберіть дату',
                            hintStyle: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF717182),
                              fontFamily: 'Rubik',
                              height: 1.0,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Save Button
                  Consumer<TransactionProvider>(
                    builder: (context, provider, child) {
                      final isValid =
                          _amountController.text.isNotEmpty &&
                          _amountController.text != '0.00' &&
                          _selectedCategory != null &&
                          _dateController.text.isNotEmpty;

                      final canSave = isValid && !provider.isLoading;

                      return SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          onPressed: canSave
                              ? () => _updateTransaction(context, provider)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: canSave
                                ? const Color(0xFF030213)
                                : const Color(0xFF030213).withOpacity(0.5),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: provider.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'Зберегти зміни',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Rubik',
                                  ),
                                ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
