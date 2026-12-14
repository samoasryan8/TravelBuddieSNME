import 'package:flutter/material.dart';
import '../models/place_model.dart';
import '../models/trip_model.dart';
import '../shared_widgets/custom_text_field.dart';
import '../shared_widgets/empty_state_widget.dart';
import '../theme/app_theme.dart';
import 'auth_provider.dart';
import 'login_screen.dart';

class ArchiveProfileScreen extends StatefulWidget {
  const ArchiveProfileScreen({super.key});

  @override
  State<ArchiveProfileScreen> createState() => _ArchiveProfileScreenState();
}

class _ArchiveProfileScreenState extends State<ArchiveProfileScreen> {
  final _auth = AuthProvider.instance;
  String _selectedTab = 'trips'; // 'trips' կամ 'places'

  @override
  void initState() {
    super.initState();
    _auth.loadArchiveData();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'TB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _openEditProfileModal() {
    final user = _auth.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.fullName);
    final emailController = TextEditingController(text: user.email);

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Խմբագրել պրոֆիլը',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: nameController,
                  label: 'Անուն Ազգանուն',
                  icon: Icons.person_rounded,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Մուտքագրեք ձեր անունը'
                      : null,
                ),
                CustomTextField(
                  controller: emailController,
                  label: 'Էլ. փոստ',
                  icon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Մուտքագրեք էլ. փոստը';
                    }
                    if (!val.contains('@')) {
                      return 'Մուտքագրեք ճիշտ էլ. փոստ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final error = await _auth.updateProfile(
                      fullName: nameController.text,
                      email: emailController.text,
                    );

                    if (!mounted || !ctx.mounted) return;

                    if (error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Պրոֆիլի տվյալները թարմացվեցին'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('Պահպանել փոփոխությունները'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Դուրս գալ հաշվից'),
        content: const Text('Վստա՞հ եք, որ ուզում եք դուրս գալ ձեր հաշվից։'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Չեղարկել'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _auth.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
            child: const Text(
              'Դուրս գալ',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _auth,
      builder: (context, _) {
        final userName = _auth.currentUser?.fullName ?? 'Ճանապարհորդ';
        final userEmail = _auth.currentUser?.email ?? 'demo@travelbuddie.am';
        final archivedTrips = _auth.archivedTrips;
        final visitedPlaces = _auth.visitedPlaces;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Պրոֆիլ և Արխիվ'),
            actions: [
              IconButton(
                tooltip: 'Դուրս գալ',
                icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                onPressed: _confirmLogout,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Օգտատիրոջ պրոֆիլի քարտ
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          _getInitials(userName),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userEmail,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Խմբագրել պրոֆիլը',
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: AppColors.primary,
                        ),
                        onPressed: _openEditProfileModal,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Վիճակագրական քարտեր
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.history_rounded,
                        count: archivedTrips.length.toString(),
                        label: 'Նախորդ ուղևորություն',
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.where_to_vote_rounded,
                        count: visitedPlaces.length.toString(),
                        label: 'Այցելված վայրեր',
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Բաժինների փոխարկիչ
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(
                          child: Text('Նախորդ ուղևորություններ'),
                        ),
                        selected: _selectedTab == 'trips',
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _selectedTab == 'trips'
                              ? Colors.white
                              : AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedTab = 'trips'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(
                          child: Text('Այցելված վայրեր'),
                        ),
                        selected: _selectedTab == 'places',
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _selectedTab == 'places'
                              ? Colors.white
                              : AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedTab = 'places'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Ցանկի պարունակությունը
                Expanded(
                  child: _selectedTab == 'trips'
                      ? _buildArchivedTripsList(archivedTrips)
                      : _buildVisitedPlacesList(visitedPlaces),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildArchivedTripsList(List<TripModel> trips) {
    if (trips.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.luggage_rounded,
        title: 'Ավարտված ուղևորություններ դեռ չկան',
        subtitle:
        'Երբ ավարտես որևէ ճանապարհորդություն, այն կպահպանվի այս արխիվում',
      );
    }

    return ListView.separated(
      itemCount: trips.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final trip = trips[index];
        final dateRange =
            '${_formatDate(trip.startDate)} - ${_formatDate(trip.endDate)}';

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          trip.destination,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trip.id != null)
                    IconButton(
                      tooltip: 'Հեռացնել արխիվից',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                      onPressed: () => _auth.removeArchivedTrip(trip.id!),
                    ),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$dateRange (${trip.durationInDays} օր)',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                  Text(
                    '${trip.totalBudget.toStringAsFixed(0)} ֏',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVisitedPlacesList(List<PlaceModel> places) {
    if (places.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.explore_off_rounded,
        title: 'Այցելված վայրեր դեռ չկան',
        subtitle:
        'Ցանկալի վայրերի բաժնում նշիր վայրերը որպես այցելված՝ այստեղ տեսնելու համար',
      );
    }

    return ListView.separated(
      itemCount: places.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final place = places[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.place_rounded,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
              if (place.id != null)
                IconButton(
                  tooltip: 'Հեռացնել ցանկից',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  onPressed: () => _auth.removeVisitedPlace(place.id!),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}