import 'package:flutter/material.dart';
import '../auth_and_archive/auth_provider.dart';
import '../models/expense_model.dart';
import '../models/trip_model.dart';
import '../services/travel_service.dart';
import '../shared_widgets/custom_text_field.dart';
import '../shared_widgets/empty_state_widget.dart';
import '../theme/app_theme.dart';

class BudgetExpensesScreen extends StatefulWidget {
  final TripModel? trip;
  final bool showAppBar;

  const BudgetExpensesScreen({
    super.key,
    this.trip,
    this.showAppBar = true,
  });

  @override
  State<BudgetExpensesScreen> createState() => _BudgetExpensesScreenState();
}

class _BudgetExpensesScreenState extends State<BudgetExpensesScreen> {
  static const List<String> _categories = [
    'Տրանսպորտ',
    'Հյուրանոց',
    'Սնունդ',
    'Ժամանց',
    'Այլ',
  ];

  final TravelService _travelService = TravelService.instance;

  List<TripModel> _availableTrips = [];
  List<ExpenseModel> _expenses = [];
  int? _selectedTripId;
  String _selectedCategoryFilter = 'Բոլորը';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    if (widget.trip != null && widget.trip!.id != null) {
      _availableTrips = [widget.trip!];
      _selectedTripId = widget.trip!.id;
    } else {
      final userId = AuthProvider.instance.currentUserId;
      final trips = await _travelService.getTrips(userId, isCompleted: false);
      _availableTrips = trips;
      if (_availableTrips.isNotEmpty) {
        _selectedTripId = _availableTrips.first.id;
      }
    }

    if (_selectedTripId != null) {
      _expenses = await _travelService.getExpenses(_selectedTripId!);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _onTripChanged(int tripId) async {
    setState(() {
      _selectedTripId = tripId;
      _isLoading = true;
    });
    final expenses = await _travelService.getExpenses(tripId);
    if (!mounted) return;
    setState(() {
      _expenses = expenses;
      _isLoading = false;
    });
  }

  TripModel? get _currentTrip {
    if (_availableTrips.isEmpty || _selectedTripId == null) return null;
    return _availableTrips.firstWhere(
          (t) => t.id == _selectedTripId,
      orElse: () => _availableTrips.first,
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Տրանսպորտ':
        return Icons.directions_car_rounded;
      case 'Հյուրանոց':
        return Icons.hotel_rounded;
      case 'Սնունդ':
        return Icons.restaurant_rounded;
      case 'Ժամանց':
        return Icons.attractions_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Տրանսպորտ':
        return AppColors.primary;
      case 'Հյուրանոց':
        return const Color(0xFF3A86FF);
      case 'Սնունդ':
        return AppColors.secondary;
      case 'Ժամանց':
        return AppColors.success;
      default:
        return AppColors.textGrey;
    }
  }

  void _openAddExpenseModal() {
    if (_selectedTripId == null) return;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String selectedCategory = _categories.first;
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Գրանցել նոր ծախս',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: titleController,
                        label: 'Ծախսի անվանումը',
                        icon: Icons.receipt_long_rounded,
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Մուտքագրեք ծախսի անվանումը'
                            : null,
                      ),
                      CustomTextField(
                        controller: amountController,
                        label: 'Գումարը (֏)',
                        icon: Icons.payments_rounded,
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Մուտքագրեք գումարը';
                          }
                          final parsed = double.tryParse(val.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Մուտքագրեք դրական թիվ';
                          }
                          return null;
                        },
                      ),
                      const Text(
                        'Կատեգորիա',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((category) {
                          final isSelected = selectedCategory == category;
                          return ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textDark,
                              fontWeight: FontWeight.w500,
                            ),
                            onSelected: (_) {
                              setModalState(() => selectedCategory = category);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2025),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_rounded, size: 18),
                        label: Text('Ամսաթիվ՝ ${_formatDate(selectedDate)}'),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final newExpense = ExpenseModel(
                              tripId: _selectedTripId!,
                              title: titleController.text.trim(),
                              amount: double.parse(amountController.text.trim()),
                              category: selectedCategory,
                              date: selectedDate,
                            );
                            final saved =
                            await _travelService.addExpense(newExpense);
                            if (!mounted || !ctx.mounted) return;
                            setState(() => _expenses.insert(0, saved));
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('Պահպանել ծախսը'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteExpense(ExpenseModel expense) async {
    if (expense.id != null) {
      await _travelService.deleteExpense(expense.id!);
    }
    if (!mounted) return;
    setState(() {
      _expenses.removeWhere((e) => e.id == expense.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar:
        widget.showAppBar ? AppBar(title: const Text('Բյուջե և ծախսեր')) : null,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_selectedTripId == null || _currentTrip == null) {
      return Scaffold(
        appBar:
        widget.showAppBar ? AppBar(title: const Text('Բյուջե և ծախսեր')) : null,
        body: const EmptyStateWidget(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Ակտիվ ուղևորություններ չկան',
          subtitle: 'Նախ ստեղծիր ուղևորություն՝ բյուջեն վերահսկելու համար',
        ),
      );
    }

    final totalBudget = _currentTrip!.totalBudget;
    final totalSpent =
    _expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final remaining = totalBudget - totalSpent;
    final isOverBudget = remaining < 0;
    final ratio = totalBudget <= 0
        ? 0.0
        : (totalSpent / totalBudget).clamp(0.0, 1.0);

    final filteredExpenses = _expenses.where((e) {
      if (_selectedCategoryFilter == 'Բոլորը') return true;
      return e.category == _selectedCategoryFilter;
    }).toList();

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
        title: const Text('Բյուջե և ծախսեր'),
      )
          : null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ուղևորության ընտրիչ
            if (widget.trip == null) ...[
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedTripId,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primary,
                    ),
                    items: _availableTrips.map((trip) {
                      return DropdownMenuItem<int>(
                        value: trip.id,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.flight_takeoff_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                trip.title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) _onTripChanged(val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Բյուջեի ամփոփիչ քարտ
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Նախատեսված բյուջե',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${totalBudget.toStringAsFixed(0)} ֏',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isOverBudget ? AppColors.error : AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ծախսված',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${totalSpent.toStringAsFixed(0)} ֏',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            isOverBudget ? 'Գերածախս' : 'Մնացորդ',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${remaining.abs().toStringAsFixed(0)} ֏',
                            style: TextStyle(
                              color: isOverBudget
                                  ? const Color(0xFFFFB4B4)
                                  : Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Կատեգորիաների ֆիլտր
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['Բոլորը', ..._categories].map((category) {
                  final isSelected = _selectedCategoryFilter == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategoryFilter = category);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 12),

            // Ծախսերի ցանկ
            Expanded(
              child: filteredExpenses.isEmpty
                  ? const EmptyStateWidget(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Գրանցված ծախսեր դեռ չկան',
                subtitle:
                'Սեղմիր «Գրանցել ծախս» կոճակը՝ բյուջեն վերահսկելու համար',
              )
                  : ListView.separated(
                itemCount: filteredExpenses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final expense = filteredExpenses[index];
                  final color = _getCategoryColor(expense.category);

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getCategoryIcon(expense.category),
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                expense.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${expense.category} • ${_formatDate(expense.date)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${expense.amount.toStringAsFixed(0)} ֏',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ջնջել',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                          onPressed: () => _deleteExpense(expense),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpenseModal,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Գրանցել ծախս'),
      ),
    );
  }
}