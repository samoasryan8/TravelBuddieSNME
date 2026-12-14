import 'package:flutter/material.dart';
import '../auth_and_archive/auth_provider.dart';
import '../models/place_model.dart';
import '../services/travel_service.dart';
import '../shared_widgets/custom_text_field.dart';
import '../shared_widgets/empty_state_widget.dart';
import '../theme/app_theme.dart';

class WishlistPlacesScreen extends StatefulWidget {
  const WishlistPlacesScreen({super.key});

  @override
  State<WishlistPlacesScreen> createState() => _WishlistPlacesScreenState();
}

class _WishlistPlacesScreenState extends State<WishlistPlacesScreen> {
  final TravelService _travelService = TravelService.instance;
  String _filter = 'all'; // 'all', 'wishlist', 'visited'
  List<PlaceModel> _places = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    final userId = AuthProvider.instance.currentUserId;
    final places = await _travelService.getPlaces(userId);
    if (!mounted) return;
    setState(() {
      _places = places;
      _isLoading = false;
    });
  }

  void _openAddPlaceModal() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
                    'Ավելացնել ցանկալի վայր',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: nameController,
                    label: 'Վայրի անվանումը',
                    icon: Icons.place_rounded,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Մուտքագրեք վայրի անվանումը'
                        : null,
                  ),
                  CustomTextField(
                    controller: locationController,
                    label: 'Քաղաք / Երկիր',
                    icon: Icons.public_rounded,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Մուտքագրեք քաղաքը կամ երկիրը'
                        : null,
                  ),
                  CustomTextField(
                    controller: descController,
                    label: 'Նկարագրություն կամ նշում (ոչ պարտադիր)',
                    icon: Icons.description_rounded,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        final newPlace = PlaceModel(
                          userId: AuthProvider.instance.currentUserId,
                          name: nameController.text.trim(),
                          countryOrCity: locationController.text.trim(),
                          description: descController.text.trim().isEmpty
                              ? null
                              : descController.text.trim(),
                        );
                        final savedPlace =
                        await _travelService.addPlace(newPlace);
                        if (!mounted || !ctx.mounted) return;
                        setState(() => _places.insert(0, savedPlace));
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text('Պահպանել ցանկում'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleVisited(PlaceModel place) async {
    final updated = place.copyWith(isVisited: !place.isVisited);
    await _travelService.updatePlace(updated);
    await AuthProvider.instance.loadArchiveData();

    if (!mounted) return;
    setState(() {
      final index = _places.indexWhere((p) => p.id == place.id);
      if (index != -1) {
        _places[index] = updated;
      }
    });
    if (updated.isVisited) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('«${place.name}»-ը պահպանվեց այցելված վայրերի բաժնում'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredPlaces = _places.where((p) {
      if (_filter == 'wishlist') return !p.isVisited;
      if (_filter == 'visited') return p.isVisited;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ցանկալի վայրեր'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Ֆիլտրման կոճակներ
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Բոլորը'),
                  selected: _filter == 'all',
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _filter == 'all' ? Colors.white : AppColors.textDark,
                  ),
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Ցանկալի'),
                  selected: _filter == 'wishlist',
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _filter == 'wishlist'
                        ? Colors.white
                        : AppColors.textDark,
                  ),
                  onSelected: (_) => setState(() => _filter = 'wishlist'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Այցելված'),
                  selected: _filter == 'visited',
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _filter == 'visited'
                        ? Colors.white
                        : AppColors.textDark,
                  ),
                  onSelected: (_) => setState(() => _filter = 'visited'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredPlaces.isEmpty
                  ? const EmptyStateWidget(
                icon: Icons.favorite_border_rounded,
                title: 'Այս բաժնում վայրեր չկան',
                subtitle: 'Ավելացրու վայրեր, որոնք երազում ես տեսնել',
              )
                  : ListView.separated(
                itemCount: filteredPlaces.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final place = filteredPlaces[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: place.isVisited
                            ? AppColors.success.withValues(alpha: 0.4)
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (place.isVisited
                                ? AppColors.success
                                : AppColors.secondary)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            place.isVisited
                                ? Icons.check_circle_rounded
                                : Icons.favorite_rounded,
                            color: place.isVisited
                                ? AppColors.success
                                : AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                place.countryOrCity,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (place.description != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  place.description!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: place.isVisited
                              ? 'Վերադարձնել ցանկալիներ'
                              : 'Նշել որպես այցելված',
                          icon: Icon(
                            place.isVisited
                                ? Icons.undo_rounded
                                : Icons.check_circle_outline_rounded,
                            color: AppColors.success,
                          ),
                          onPressed: () => _toggleVisited(place),
                        ),
                        IconButton(
                          icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error),
                          onPressed: () async {
                            if (place.id != null) {
                              await _travelService
                                  .deletePlace(place.id!);
                              await AuthProvider.instance
                                  .loadArchiveData();
                            }
                            if (!mounted) return;
                            setState(() {
                              _places.removeWhere(
                                      (p) => p.id == place.id);
                            });
                          },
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
        onPressed: _openAddPlaceModal,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Ավելացնել վայր'),
      ),
    );
  }
}