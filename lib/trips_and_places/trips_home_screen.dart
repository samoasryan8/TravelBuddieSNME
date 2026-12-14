// import 'package:flutter/material.dart';
// import '../auth_and_archive/auth_provider.dart';
// import '../models/trip_model.dart';
// import '../services/travel_service.dart';
// import '../shared_widgets/custom_text_field.dart';
// import '../shared_widgets/empty_state_widget.dart';
// import '../theme/app_theme.dart';
// import 'itinerary_screen.dart';
//
// class TripsHomeScreen extends StatefulWidget {
//   const TripsHomeScreen({super.key});
//
//   @override
//   State<TripsHomeScreen> createState() => _TripsHomeScreenState();
// }
//
// class _TripsHomeScreenState extends State<TripsHomeScreen> {
//   final TravelService _travelService = TravelService.instance;
//   List<TripModel> _trips = [];
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadTrips();
//   }
//
//   Future<void> _loadTrips() async {
//     final userId = AuthProvider.instance.currentUserId;
//     final trips = await _travelService.getTrips(userId, isCompleted: false);
//     if (!mounted) return;
//     setState(() {
//       _trips = trips;
//       _isLoading = false;
//     });
//   }
//
//   String _formatDate(DateTime date) {
//     final day = date.day.toString().padLeft(2, '0');
//     final month = date.month.toString().padLeft(2, '0');
//     return '$day.$month.${date.year}';
//   }
//
//   void _openCreateTripModal() {
//     final formKey = GlobalKey<FormState>();
//     final titleController = TextEditingController();
//     final destinationController = TextEditingController();
//     final budgetController = TextEditingController();
//
//     DateTime startDate = DateTime.now().add(const Duration(days: 7));
//     DateTime endDate = DateTime.now().add(const Duration(days: 10));
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: AppColors.surface,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return Padding(
//               padding: EdgeInsets.only(
//                 left: 16,
//                 right: 16,
//                 top: 20,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//               ),
//               child: Form(
//                 key: formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Նոր ճանապարհորդություն',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.textDark,
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       CustomTextField(
//                         controller: titleController,
//                         label: 'Ուղևորության անվանումը',
//                         icon: Icons.flight_takeoff_rounded,
//                         validator: (val) => val == null || val.trim().isEmpty
//                             ? 'Մուտքագրեք անվանումը'
//                             : null,
//                       ),
//                       CustomTextField(
//                         controller: destinationController,
//                         label: 'Ուղղությունը (Քաղաք, Երկիր)',
//                         icon: Icons.place_rounded,
//                         validator: (val) => val == null || val.trim().isEmpty
//                             ? 'Մուտքագրեք ուղղությունը'
//                             : null,
//                       ),
//                       CustomTextField(
//                         controller: budgetController,
//                         label: 'Նախատեսված բյուջե (֏)',
//                         icon: Icons.account_balance_wallet_rounded,
//                         keyboardType: TextInputType.number,
//                         validator: (val) {
//                           if (val == null || val.trim().isEmpty) {
//                             return 'Մուտքագրեք բյուջեն';
//                           }
//                           if (double.tryParse(val.trim()) == null) {
//                             return 'Մուտքագրեք ճիշտ թիվ';
//                           }
//                           return null;
//                         },
//                       ),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: OutlinedButton.icon(
//                               onPressed: () async {
//                                 final picked = await showDatePicker(
//                                   context: context,
//                                   initialDate: startDate,
//                                   firstDate: DateTime(2025),
//                                   lastDate: DateTime(2030),
//                                 );
//                                 if (picked != null) {
//                                   setModalState(() {
//                                     startDate = picked;
//                                     if (endDate.isBefore(startDate)) {
//                                       endDate = startDate;
//                                     }
//                                   });
//                                 }
//                               },
//                               icon: const Icon(Icons.calendar_today_rounded, size: 18),
//                               label: Text('Սկիզբ՝ ${_formatDate(startDate)}'),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: OutlinedButton.icon(
//                               onPressed: () async {
//                                 final picked = await showDatePicker(
//                                   context: context,
//                                   initialDate: endDate,
//                                   firstDate: startDate,
//                                   lastDate: DateTime(2030),
//                                 );
//                                 if (picked != null) {
//                                   setModalState(() => endDate = picked);
//                                 }
//                               },
//                               icon: const Icon(Icons.event_rounded, size: 18),
//                               label: Text('Ավարտ՝ ${_formatDate(endDate)}'),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton(
//                         onPressed: () async {
//                           if (formKey.currentState!.validate()) {
//                             final newTrip = TripModel(
//                               userId: AuthProvider.instance.currentUserId,
//                               title: titleController.text.trim(),
//                               destination: destinationController.text.trim(),
//                               startDate: startDate,
//                               endDate: endDate,
//                               totalBudget: double.parse(budgetController.text.trim()),
//                             );
//                             final savedTrip = await _travelService.createTrip(newTrip);
//                             if (!mounted || !ctx.mounted) return;
//                             setState(() => _trips.insert(0, savedTrip));
//                             Navigator.pop(ctx);
//                           }
//                         },
//                         child: const Text('Ստեղծել ուղևորությունը'),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _markAsCompleted(TripModel trip) async {
//     await _travelService.updateTrip(trip.copyWith(isCompleted: true));
//     await AuthProvider.instance.loadArchiveData();
//     if (!mounted) return;
//     setState(() {
//       _trips.removeWhere((t) => t.id == trip.id);
//     });
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('«${trip.title}»-ը տեղափոխվեց նախորդ ճանապարհորդությունների արխիվ'),
//         backgroundColor: AppColors.success,
//       ),
//     );
//   }
//
//   Future<void> _deleteTrip(TripModel trip) async {
//     if (trip.id != null) {
//       await _travelService.deleteTrip(trip.id!);
//     }
//     if (!mounted) return;
//     setState(() {
//       _trips.removeWhere((t) => t.id == trip.id);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('TravelBuddie'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Վերևի տեղեկատվական քարտ
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: AppColors.primary,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Պլանավորիր հաջորդ արկածդ',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         Text(
//                           'Ակտիվ ուղևորություններ՝ ${_trips.length}',
//                           style: TextStyle(
//                             color: Colors.white.withValues(alpha: 0.85),
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const Icon(
//                     Icons.explore_rounded,
//                     color: Colors.white,
//                     size: 44,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               'Իմ ճանապարհորդությունները',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.textDark,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Expanded(
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : _trips.isEmpty
//                   ? const EmptyStateWidget(
//                 icon: Icons.luggage_rounded,
//                 title: 'Դեռ չունես պլանավորված ուղևորություն',
//                 subtitle: 'Սեղմիր ներքևի «Նոր ուղևորություն» կոճակը՝ սկսելու համար',
//               )
//                   : ListView.separated(
//                 itemCount: _trips.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 12),
//                 itemBuilder: (context, index) {
//                   final trip = _trips[index];
//                   return _TripCard(
//                     trip: trip,
//                     dateRange:
//                     '${_formatDate(trip.startDate)} - ${_formatDate(trip.endDate)}',
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => ItineraryScreen(trip: trip),
//                         ),
//                       );
//                     },
//                     onComplete: () => _markAsCompleted(trip),
//                     onDelete: () => _deleteTrip(trip),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: _openCreateTripModal,
//         backgroundColor: AppColors.primary,
//         foregroundColor: Colors.white,
//         icon: const Icon(Icons.add_rounded),
//         label: const Text('Նոր ուղևորություն'),
//       ),
//     );
//   }
// }
//
// class _TripCard extends StatelessWidget {
//   final TripModel trip;
//   final String dateRange;
//   final VoidCallback onTap;
//   final VoidCallback onComplete;
//   final VoidCallback onDelete;
//
//   const _TripCard({
//     required this.trip,
//     required this.dateRange,
//     required this.onTap,
//     required this.onComplete,
//     required this.onDelete,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(16),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.surface,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: Colors.grey.shade200),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: AppColors.primary.withValues(alpha: 0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: const Icon(
//                     Icons.flight_takeoff_rounded,
//                     color: AppColors.primary,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         trip.title,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.textDark,
//                         ),
//                       ),
//                       const SizedBox(height: 2),
//                       Row(
//                         children: [
//                           const Icon(Icons.place_rounded,
//                               size: 14, color: AppColors.secondary),
//                           const SizedBox(width: 4),
//                           Text(
//                             trip.destination,
//                             style: const TextStyle(
//                               fontSize: 13,
//                               color: AppColors.textGrey,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 PopupMenuButton<String>(
//                   onSelected: (value) {
//                     if (value == 'complete') onComplete();
//                     if (value == 'delete') onDelete();
//                   },
//                   itemBuilder: (context) => [
//                     const PopupMenuItem(
//                       value: 'complete',
//                       child: Row(
//                         children: [
//                           Icon(Icons.check_circle_rounded, color: AppColors.success),
//                           SizedBox(width: 8),
//                           Text('Ավարտել ուղևորությունը'),
//                         ],
//                       ),
//                     ),
//                     const PopupMenuItem(
//                       value: 'delete',
//                       child: Row(
//                         children: [
//                           Icon(Icons.delete_rounded, color: AppColors.error),
//                           SizedBox(width: 8),
//                           Text('Ջնջել'),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const Divider(height: 24),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     const Icon(Icons.date_range_rounded,
//                         size: 16, color: AppColors.textGrey),
//                     const SizedBox(width: 6),
//                     Text(
//                       '$dateRange (${trip.durationInDays} օր)',
//                       style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: AppColors.secondary.withValues(alpha: 0.15),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     '${trip.totalBudget.toStringAsFixed(0)} ֏',
//                     style: const TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textDark,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../auth_and_archive/auth_provider.dart';
import '../models/tour_package_model.dart';
import '../models/trip_model.dart';
import '../services/travel_service.dart';
import '../shared_widgets/empty_state_widget.dart';
import '../theme/app_theme.dart';
import 'itinerary_screen.dart';

class TripsHomeScreen extends StatefulWidget {
  const TripsHomeScreen({super.key});

  @override
  State<TripsHomeScreen> createState() => _TripsHomeScreenState();
}

class _TripsHomeScreenState extends State<TripsHomeScreen> {
  final TravelService _travelService = TravelService.instance;
  List<TourPackageModel> _packages = [];
  List<TripModel> _myTrips = [];
  bool _isLoading = true;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userId = AuthProvider.instance.currentUserId;
    final packages = await _travelService.getTourPackages();
    final trips = await _travelService.getTrips(userId, isCompleted: false);
    if (!mounted) return;
    setState(() {
      _packages = packages;
      _myTrips = trips;
      _isLoading = false;
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  void _openPackageDetails(TourPackageModel pkg) {
    final alreadyBooked = _myTrips.any((t) => t.title == pkg.title);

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
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.9,
              minChildSize: 0.5,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.public_rounded,
                              color: AppColors.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pkg.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.place_rounded,
                                        size: 16, color: AppColors.secondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      pkg.destination,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ժամկետներ և տևողություն',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.textGrey),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatDate(pkg.startDate)} - ${_formatDate(pkg.endDate)} (${pkg.durationDays} օր)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Փաթեթի արժեք',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.textGrey),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${pkg.price.toStringAsFixed(0)} ֏',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Նկարագրություն',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pkg.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Ինչ է ներառված արժեքի մեջ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text(
                          pkg.included,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _isBooking || alreadyBooked
                              ? null
                              : () async {
                            setModalState(() => _isBooking = true);
                            setState(() => _isBooking = true);

                            final bookedTrip =
                            await _travelService.bookTourPackage(
                              userId: AuthProvider.instance.currentUserId,
                              package: pkg,
                            );

                            if (!mounted || !ctx.mounted) return;
                            setState(() {
                              _myTrips.insert(0, bookedTrip);
                              _isBooking = false;
                            });
                            Navigator.pop(ctx);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '«${pkg.title}» ուղղությունը հաջողությամբ ընտրվեց',
                                ),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                          icon: Icon(
                            alreadyBooked
                                ? Icons.check_circle_rounded
                                : Icons.check_rounded,
                          ),
                          label: Text(
                            alreadyBooked
                                ? 'Արդեն ընտրված է'
                                : _isBooking
                                ? 'Ամրագրվում է...'
                                : 'Ընտրել այս ուղղությունը (${pkg.price.toStringAsFixed(0)} ֏)',
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _markAsCompleted(TripModel trip) async {
    await _travelService.updateTrip(trip.copyWith(isCompleted: true));
    await AuthProvider.instance.loadArchiveData();
    if (!mounted) return;
    setState(() {
      _myTrips.removeWhere((t) => t.id == trip.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('«${trip.title}»-ը տեղափոխվեց ավարտված տուրերի արխիվ'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _cancelBooking(TripModel trip) async {
    if (trip.id != null) {
      await _travelService.deleteTrip(trip.id!);
    }
    if (!mounted) return;
    setState(() {
      _myTrips.removeWhere((t) => t.id == trip.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ամրագրումը չեղարկվեց'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TravelBuddie տուրիստական'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textGrey,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(
                icon: Icon(Icons.explore_rounded),
                text: 'Ուղղություններ',
              ),
              Tab(
                icon: Icon(Icons.luggage_rounded),
                text: 'Իմ ընտրածները',
              ),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
          children: [
            // ԲԱԺԻՆ 1․ ՏՈՒՐԻՍՏԱԿԱՆ ԸՆԿԵՐՈՒԹՅԱՆ ՊԱՏՐԱՍՏԻ ՈՒՂՂՈՒԹՅՈՒՆՆԵՐ
            Padding(
              padding: const EdgeInsets.all(16),
              child: _packages.isEmpty
                  ? const EmptyStateWidget(
                icon: Icons.explore_off_rounded,
                title: 'Հասանելի ուղղություններ չկան',
                subtitle: 'Տվյալ պահին տուր-փաթեթներ առկա չեն',
              )
                  : ListView.separated(
                itemCount: _packages.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final pkg = _packages[index];
                  final isBooked =
                  _myTrips.any((t) => t.title == pkg.title);
                  return _TourPackageCard(
                    package: pkg,
                    isBooked: isBooked,
                    dateRange:
                    '${_formatDate(pkg.startDate)} - ${_formatDate(pkg.endDate)}',
                    onTap: () => _openPackageDetails(pkg),
                  );
                },
              ),
            ),

            // ԲԱԺԻՆ 2․ ՕԳՏԱՏԻՐՈՋ ԸՆՏՐԱԾ ՏՈՒՐԵՐԸ
            Padding(
              padding: const EdgeInsets.all(16),
              child: _myTrips.isEmpty
                  ? const EmptyStateWidget(
                icon: Icons.luggage_rounded,
                title: 'Դեռ չունեք ընտրված ուղղություն',
                subtitle:
                'Անցեք «Ուղղություններ» բաժին և ընտրեք Ձեզ հարմար փաթեթը',
              )
                  : ListView.separated(
                itemCount: _myTrips.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final trip = _myTrips[index];
                  return _BookedTripCard(
                    trip: trip,
                    dateRange:
                    '${_formatDate(trip.startDate)} - ${_formatDate(trip.endDate)}',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ItineraryScreen(trip: trip),
                        ),
                      );
                    },
                    onComplete: () => _markAsCompleted(trip),
                    onCancel: () => _cancelBooking(trip),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TourPackageCard extends StatelessWidget {
  final TourPackageModel package;
  final bool isBooked;
  final String dateRange;
  final VoidCallback onTap;

  const _TourPackageCard({
    required this.package,
    required this.isBooked,
    required this.dateRange,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isBooked
                ? AppColors.success.withValues(alpha: 0.5)
                : Colors.grey.shade200,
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
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.flight_takeoff_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        package.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.place_rounded,
                              size: 14, color: AppColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            package.destination,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isBooked)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Ընտրված',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              package.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
              ),
            ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.date_range_rounded,
                        size: 16, color: AppColors.textGrey),
                    const SizedBox(width: 6),
                    Text(
                      '$dateRange (${package.durationDays} օր)',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${package.price.toStringAsFixed(0)} ֏',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BookedTripCard extends StatelessWidget {
  final TripModel trip;
  final String dateRange;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback onCancel;

  const _BookedTripCard({
    required this.trip,
    required this.dateRange,
    required this.onTap,
    required this.onComplete,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.card_travel_rounded,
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
                      Row(
                        children: [
                          const Icon(Icons.place_rounded,
                              size: 14, color: AppColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            trip.destination,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'complete') onComplete();
                    if (value == 'cancel') onCancel();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'complete',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: AppColors.success),
                          SizedBox(width: 8),
                          Text('Ավարտել տուրը'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'cancel',
                      child: Row(
                        children: [
                          Icon(Icons.cancel_rounded, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Չեղարկել ամրագրումը'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.date_range_rounded,
                        size: 16, color: AppColors.textGrey),
                    const SizedBox(width: 6),
                    Text(
                      '$dateRange (${trip.durationInDays} օր)',
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textGrey),
                    ),
                  ],
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${trip.totalBudget.toStringAsFixed(0)} ֏',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}