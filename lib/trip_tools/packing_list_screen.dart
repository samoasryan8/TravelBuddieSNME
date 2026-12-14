import 'package:flutter/material.dart';
import '../auth_and_archive/auth_provider.dart';
import '../models/packing_item_model.dart';
import '../models/trip_model.dart';
import '../services/travel_service.dart';
import '../shared_widgets/custom_text_field.dart';
import '../shared_widgets/empty_state_widget.dart';
import '../theme/app_theme.dart';
import 'budget_expenses_screen.dart';

class PackingListScreen extends StatefulWidget {
  final TripModel? trip;
  final bool showAppBar;

  const PackingListScreen({
    super.key,
    this.trip,
    this.showAppBar = true,
  });

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen> {
  static const List<String> _categories = [
    'Փաստաթղթեր',
    'Հագուստ',
    'Տեխնիկա',
    'Ընդհանուր',
  ];

  final TravelService _travelService = TravelService.instance;

  List<TripModel> _availableTrips = [];
  List<PackingItemModel> _items = [];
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
      _items = await _travelService.getPackingItems(_selectedTripId!);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _onTripChanged(int tripId) async {
    setState(() {
      _selectedTripId = tripId;
      _isLoading = true;
    });
    final items = await _travelService.getPackingItems(tripId);
    if (!mounted) return;
    setState(() {
      _items = items;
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

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Փաստաթղթեր':
        return Icons.badge_rounded;
      case 'Հագուստ':
        return Icons.checkroom_rounded;
      case 'Տեխնիկա':
        return Icons.devices_rounded;
      default:
        return Icons.backpack_rounded;
    }
  }

  void _openAddItemModal() {
    if (_selectedTripId == null) return;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    String selectedCategory = _categories.first;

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
                        'Ավելացնել անհրաժեշտ իր',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: titleController,
                        label: 'Իրի անվանումը',
                        icon: Icons.luggage_rounded,
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Մուտքագրեք իրի անվանումը'
                            : null,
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
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final newItem = PackingItemModel(
                              tripId: _selectedTripId!,
                              title: titleController.text.trim(),
                              category: selectedCategory,
                            );
                            final saved =
                            await _travelService.addPackingItem(newItem);
                            if (!mounted || !ctx.mounted) return;
                            setState(() => _items.insert(0, saved));
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('Ավելացնել ցանկում'),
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

  Future<void> _togglePacked(PackingItemModel item, bool? value) async {
    final updated = item.copyWith(isPacked: value ?? false);
    await _travelService.updatePackingItem(updated);
    if (!mounted) return;
    setState(() {
      final index = _items.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        _items[index] = updated;
      }
    });
  }

  Future<void> _deleteItem(PackingItemModel item) async {
    if (item.id != null) {
      await _travelService.deletePackingItem(item.id!);
    }
    if (!mounted) return;
    setState(() {
      _items.removeWhere((i) => i.id == item.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: widget.showAppBar ? AppBar(title: const Text('Իրերի ցանկ')) : null,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_selectedTripId == null || _currentTrip == null) {
      return Scaffold(
        appBar: widget.showAppBar ? AppBar(title: const Text('Իրերի ցանկ')) : null,
        body: const EmptyStateWidget(
          icon: Icons.luggage_rounded,
          title: 'Ակտիվ ուղևորություններ չկան',
          subtitle: 'Նախ ստեղծիր ուղևորություն՝ իրերի ցանկը կազմելու համար',
        ),
      );
    }

    final packedCount = _items.where((item) => item.isPacked).length;
    final totalCount = _items.length;
    final progress = totalCount == 0 ? 0.0 : packedCount / totalCount;

    final filteredItems = _items.where((item) {
      if (_selectedCategoryFilter == 'Բոլորը') return true;
      return item.category == _selectedCategoryFilter;
    }).toList();

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
        title: const Text('Իրերի ցանկ'),
        actions: [
          IconButton(
            tooltip: 'Բյուջե և ծախսեր',
            icon: const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.primary,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      BudgetExpensesScreen(trip: _currentTrip),
                ),
              );
            },
          ),
        ],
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

            // Առաջընթացի քարտ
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
                        'Ճամպրուկի պատրաստվածություն',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Հավաքված է $packedCount / $totalCount իր',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.secondary,
                      ),
                    ),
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

            // Իրերի ցանկ
            Expanded(
              child: filteredItems.isEmpty
                  ? const EmptyStateWidget(
                icon: Icons.backpack_rounded,
                title: 'Այս բաժնում իրեր դեռ չկան',
                subtitle:
                'Սեղմիր «Ավելացնել իր» կոճակը՝ ճամպրուկի ցանկը կազմելու համար',
              )
                  : ListView.separated(
                itemCount: filteredItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: item.isPacked
                            ? AppColors.success.withValues(alpha: 0.4)
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: item.isPacked,
                          activeColor: AppColors.success,
                          onChanged: (val) => _togglePacked(item, val),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: item.isPacked
                                      ? AppColors.textGrey
                                      : AppColors.textDark,
                                  decoration: item.isPacked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    _getCategoryIcon(item.category),
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.category,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ջնջել',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                          onPressed: () => _deleteItem(item),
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
        onPressed: _openAddItemModal,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ավելացնել իր'),
      ),
    );
  }
}

/// Միավորված էկրան MainNavScreen-ի «Իրեր և Բյուջե» ներդիրի համար
class TripToolsHubScreen extends StatelessWidget {
  const TripToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Իրեր և Բյուջե'),
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textGrey,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(
                icon: Icon(Icons.backpack_rounded),
                text: 'Իրերի ցանկ',
              ),
              Tab(
                icon: Icon(Icons.account_balance_wallet_rounded),
                text: 'Բյուջե և ծախսեր',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PackingListScreen(showAppBar: false),
            BudgetExpensesScreen(showAppBar: false),
          ],
        ),
      ),
    );
  }
}