// import 'package:flutter/material.dart';
// import '../models/activity_model.dart';
// import '../models/trip_model.dart';
// import '../services/travel_service.dart';
// import '../shared_widgets/custom_text_field.dart';
// import '../shared_widgets/empty_state_widget.dart';
// import '../theme/app_theme.dart';
//
// class ItineraryScreen extends StatefulWidget {
//   final TripModel trip;
//
//   const ItineraryScreen({super.key, required this.trip});
//
//   @override
//   State<ItineraryScreen> createState() => _ItineraryScreenState();
// }
//
// class _ItineraryScreenState extends State<ItineraryScreen> {
//   final TravelService _travelService = TravelService.instance;
//   int _selectedDay = 1;
//   List<ActivityModel> _activities = [];
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadActivities();
//   }
//
//   Future<void> _loadActivities() async {
//     final tripId = widget.trip.id;
//     if (tripId == null) {
//       setState(() => _isLoading = false);
//       return;
//     }
//     final items = await _travelService.getActivities(tripId);
//     if (!mounted) return;
//     setState(() {
//       _activities = items;
//       _isLoading = false;
//     });
//   }
//
//   void _openAddActivityModal() {
//     final formKey = GlobalKey<FormState>();
//     final titleController = TextEditingController();
//     final locationController = TextEditingController();
//     final notesController = TextEditingController();
//     TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 0);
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
//             final formattedTime =
//                 '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
//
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
//                       Text(
//                         'Ավելացնել գործողություն (Օր $_selectedDay)',
//                         style: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.textDark,
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       CustomTextField(
//                         controller: titleController,
//                         label: 'Ի՞նչ եք պլանավորում անել',
//                         icon: Icons.event_note_rounded,
//                         validator: (val) => val == null || val.trim().isEmpty
//                             ? 'Մուտքագրեք գործողությունը'
//                             : null,
//                       ),
//                       CustomTextField(
//                         controller: locationController,
//                         label: 'Վայրը (ոչ պարտադիր)',
//                         icon: Icons.location_on_rounded,
//                       ),
//                       CustomTextField(
//                         controller: notesController,
//                         label: 'Նշումներ (ոչ պարտադիր)',
//                         icon: Icons.notes_rounded,
//                       ),
//                       OutlinedButton.icon(
//                         onPressed: () async {
//                           final picked = await showTimePicker(
//                             context: context,
//                             initialTime: selectedTime,
//                           );
//                           if (picked != null) {
//                             setModalState(() => selectedTime = picked);
//                           }
//                         },
//                         icon: const Icon(Icons.access_time_rounded),
//                         label: Text('Ընտրել ժամը՝ $formattedTime'),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton(
//                         onPressed: () async {
//                           if (formKey.currentState!.validate()) {
//                             final newActivity = ActivityModel(
//                               tripId: widget.trip.id ?? 1,
//                               dayNumber: _selectedDay,
//                               title: titleController.text.trim(),
//                               time: formattedTime,
//                               location: locationController.text.trim().isEmpty
//                                   ? null
//                                   : locationController.text.trim(),
//                               notes: notesController.text.trim().isEmpty
//                                   ? null
//                                   : notesController.text.trim(),
//                             );
//                             final saved =
//                             await _travelService.addActivity(newActivity);
//                             if (!mounted || !ctx.mounted) return;
//                             setState(() => _activities.add(saved));
//                             Navigator.pop(ctx);
//                           }
//                         },
//                         child: const Text('Պահպանել գործողությունը'),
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
//   @override
//   Widget build(BuildContext context) {
//     final dayActivities = _activities
//         .where((a) => a.dayNumber == _selectedDay)
//         .toList()
//       ..sort((a, b) => a.time.compareTo(b.time));
//
//     final totalDays =
//     widget.trip.durationInDays > 0 ? widget.trip.durationInDays : 1;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.trip.title),
//       ),
//       body: Column(
//         children: [
//           // Օրերի ընտրության հորիզոնական ցանկ (Օր 1, Օր 2...)
//           Container(
//             height: 60,
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             child: ListView.separated(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               scrollDirection: Axis.horizontal,
//               itemCount: totalDays,
//               separatorBuilder: (_, __) => const SizedBox(width: 8),
//               itemBuilder: (context, index) {
//                 final day = index + 1;
//                 final isSelected = day == _selectedDay;
//                 return ChoiceChip(
//                   label: Text('Օր $day'),
//                   selected: isSelected,
//                   selectedColor: AppColors.primary,
//                   labelStyle: TextStyle(
//                     color: isSelected ? Colors.white : AppColors.textDark,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   onSelected: (_) => setState(() => _selectedDay = day),
//                 );
//               },
//             ),
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : dayActivities.isEmpty
//                   ? EmptyStateWidget(
//                 icon: Icons.schedule_rounded,
//                 title: 'Օր $_selectedDay-ի համար պլաններ չկան',
//                 subtitle:
//                 'Ավելացրու տվյալ օրվա այցելություններն ու գործողությունները',
//               )
//                   : ListView.separated(
//                 itemCount: dayActivities.length,
//                 separatorBuilder: (_, __) =>
//                 const SizedBox(height: 12),
//                 itemBuilder: (context, index) {
//                   final activity = dayActivities[index];
//                   return Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: AppColors.surface,
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(color: Colors.grey.shade200),
//                     ),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Checkbox(
//                           value: activity.isDone,
//                           activeColor: AppColors.success,
//                           onChanged: (val) async {
//                             final updated = activity.copyWith(
//                                 isDone: val ?? false);
//                             await _travelService
//                                 .updateActivity(updated);
//                             if (!mounted) return;
//                             setState(() {
//                               final idx = _activities.indexWhere(
//                                       (a) => a.id == activity.id);
//                               if (idx != -1) {
//                                 _activities[idx] = updated;
//                               }
//                             });
//                           },
//                         ),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment:
//                             CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                     horizontal: 8, vertical: 3),
//                                 decoration: BoxDecoration(
//                                   color: AppColors.primary
//                                       .withValues(alpha: 0.1),
//                                   borderRadius:
//                                   BorderRadius.circular(6),
//                                 ),
//                                 child: Text(
//                                   activity.time,
//                                   style: const TextStyle(
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.bold,
//                                     color: AppColors.primary,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 6),
//                               Text(
//                                 activity.title,
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textDark,
//                                   decoration: activity.isDone
//                                       ? TextDecoration.lineThrough
//                                       : null,
//                                 ),
//                               ),
//                               if (activity.location != null) ...[
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     const Icon(
//                                         Icons.location_on_rounded,
//                                         size: 14,
//                                         color: AppColors.secondary),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       activity.location!,
//                                       style: const TextStyle(
//                                         fontSize: 13,
//                                         color: AppColors.textGrey,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                               if (activity.notes != null) ...[
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   activity.notes!,
//                                   style: const TextStyle(
//                                     fontSize: 12,
//                                     fontStyle: FontStyle.italic,
//                                     color: AppColors.textGrey,
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ),
//                         ),
//                         IconButton(
//                           icon: const Icon(
//                               Icons.delete_outline_rounded,
//                               color: AppColors.error),
//                           onPressed: () async {
//                             if (activity.id != null) {
//                               await _travelService
//                                   .deleteActivity(activity.id!);
//                             }
//                             if (!mounted) return;
//                             setState(() {
//                               _activities.removeWhere(
//                                       (a) => a.id == activity.id);
//                             });
//                           },
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: _openAddActivityModal,
//         backgroundColor: AppColors.primary,
//         foregroundColor: Colors.white,
//         icon: const Icon(Icons.add_rounded),
//         label: const Text('Ավելացնել գործողություն'),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../models/activity_model.dart';
import '../models/trip_model.dart';
import '../services/travel_service.dart';
import '../shared_widgets/empty_state_widget.dart';
import '../theme/app_theme.dart';

class ItineraryScreen extends StatefulWidget {
  final TripModel trip;

  const ItineraryScreen({super.key, required this.trip});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  final TravelService _travelService = TravelService.instance;
  int _selectedDay = 1;
  List<ActivityModel> _activities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    final tripId = widget.trip.id;
    if (tripId == null) {
      setState(() => _isLoading = false);
      return;
    }
    final items = await _travelService.getActivities(tripId);
    if (!mounted) return;
    setState(() {
      _activities = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dayActivities = _activities
        .where((a) => a.dayNumber == _selectedDay)
        .toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    final totalDays =
    widget.trip.durationInDays > 0 ? widget.trip.durationInDays : 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trip.title),
      ),
      body: Column(
        children: [
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: totalDays,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final day = index + 1;
                final isSelected = day == _selectedDay;
                return ChoiceChip(
                  label: Text('Օր $day'),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => _selectedDay = day),
                );
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : dayActivities.isEmpty
                  ? EmptyStateWidget(
                icon: Icons.schedule_rounded,
                title: 'Օր $_selectedDay — ազատ օր',
                subtitle:
                'Այս օրվա համար նախատեսված է ազատ հանգիստ',
              )
                  : ListView.separated(
                itemCount: dayActivities.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final activity = dayActivities[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: activity.isDone,
                          activeColor: AppColors.success,
                          onChanged: (val) async {
                            final updated = activity.copyWith(
                                isDone: val ?? false);
                            await _travelService
                                .updateActivity(updated);
                            if (!mounted) return;
                            setState(() {
                              final idx = _activities.indexWhere(
                                      (a) => a.id == activity.id);
                              if (idx != -1) {
                                _activities[idx] = updated;
                              }
                            });
                          },
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.1),
                                  borderRadius:
                                  BorderRadius.circular(6),
                                ),
                                child: Text(
                                  activity.time,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                activity.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                  decoration: activity.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              if (activity.location != null) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                        Icons.location_on_rounded,
                                        size: 14,
                                        color: AppColors.secondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      activity.location!,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (activity.notes != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  activity.notes!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}