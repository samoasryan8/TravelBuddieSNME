import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/activity_model.dart';
import '../models/expense_model.dart';
import '../models/packing_item_model.dart';
import '../models/place_model.dart';
import '../models/tour_package_model.dart';
import '../models/trip_model.dart';

class TravelService {
  TravelService._internal();
  static final TravelService instance = TravelService._internal();

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<List<TourPackageModel>> getTourPackages() async {
    final rows = await _supabase
        .from('tour_packages')
        .select()
        .order('id', ascending: true);
    return rows.map((row) => TourPackageModel.fromMap(row)).toList();
  }

  Future<List<dynamic>> getPackageActivities(int packageId) async {
    final rows = await _supabase
        .from('tour_package_activities')
        .select()
        .eq('packageId', packageId)
        .order('dayNumber', ascending: true)
        .order('time', ascending: true);
    return rows;
  }

  Future<TripModel> bookTourPackage({
    required int userId,
    required TourPackageModel package,
  }) async {
    final newTrip = TripModel(
      userId: userId,
      title: package.title,
      destination: package.destination,
      startDate: package.startDate,
      endDate: package.endDate,
      totalBudget: package.price,
      isCompleted: false,
    );

    final createdTrip = await createTrip(newTrip);

    if (createdTrip.id != null) {
      final pkgActivities = await getPackageActivities(package.id);
      for (final act in pkgActivities) {
        await addActivity(
          ActivityModel(
            tripId: createdTrip.id!,
            dayNumber: ((act['dayNumber'] ?? act['daynumber']) as num).toInt(),
            title: act['title'] ?? '',
            time: act['time'] ?? '10:00',
            location: act['location'] as String?,
            notes: act['notes'] as String?,
          ),
        );
      }

      await addExpense(
        ExpenseModel(
          tripId: createdTrip.id!,
          title: 'Tour Package: ${package.title}',
          amount: package.price,
          category: 'Tour Package',
          date: DateTime.now(),
        ),
      );
    }

    return createdTrip;
  }

  Future<List<TripModel>> getTrips(int userId, {bool? isCompleted}) async {
    var query = _supabase
        .from('trips')
        .select()
        .eq('userId', userId);

    if (isCompleted != null) {
      query = query.eq('isCompleted', isCompleted);
    }

    final rows = await query.order('id', ascending: false);
    return rows.map((row) => TripModel.fromMap(row)).toList();
  }

  Future<TripModel> createTrip(TripModel trip) async {
    final data = trip.toMap()..remove('id');
    final inserted = await _supabase
        .from('trips')
        .insert(data)
        .select()
        .single();
    return TripModel.fromMap(inserted);
  }

  Future<void> updateTrip(TripModel trip) async {
    if (trip.id == null) return;
    final data = trip.toMap()..remove('id');
    await _supabase
        .from('trips')
        .update(data)
        .eq('id', trip.id!);
  }

  Future<void> deleteTrip(int tripId) async {
    await _supabase
        .from('trips')
        .delete()
        .eq('id', tripId);
  }

  Future<List<ActivityModel>> getActivities(int tripId) async {
    final rows = await _supabase
        .from('activities')
        .select()
        .eq('tripId', tripId)
        .order('dayNumber', ascending: true)
        .order('time', ascending: true);
    return rows.map((row) => ActivityModel.fromMap(row)).toList();
  }

  Future<ActivityModel> addActivity(ActivityModel activity) async {
    final data = activity.toMap()..remove('id');
    final inserted = await _supabase
        .from('activities')
        .insert(data)
        .select()
        .single();
    return ActivityModel.fromMap(inserted);
  }

  Future<void> updateActivity(ActivityModel activity) async {
    if (activity.id == null) return;
    final data = activity.toMap()..remove('id');
    await _supabase
        .from('activities')
        .update(data)
        .eq('id', activity.id!);
  }

  Future<void> deleteActivity(int activityId) async {
    await _supabase
        .from('activities')
        .delete()
        .eq('id', activityId);
  }

  Future<List<PlaceModel>> getPlaces(int userId, {bool? isVisited}) async {
    var query = _supabase
        .from('places')
        .select()
        .eq('userId', userId);

    if (isVisited != null) {
      query = query.eq('isVisited', isVisited);
    }

    final rows = await query.order('id', ascending: false);
    return rows.map((row) => PlaceModel.fromMap(row)).toList();
  }

  Future<PlaceModel> addPlace(PlaceModel place) async {
    final data = place.toMap()..remove('id');
    final inserted = await _supabase
        .from('places')
        .insert(data)
        .select()
        .single();
    return PlaceModel.fromMap(inserted);
  }

  Future<void> updatePlace(PlaceModel place) async {
    if (place.id == null) return;
    final data = place.toMap()..remove('id');
    await _supabase
        .from('places')
        .update(data)
        .eq('id', place.id!);
  }

  Future<void> deletePlace(int placeId) async {
    await _supabase
        .from('places')
        .delete()
        .eq('id', placeId);
  }

  Future<List<PackingItemModel>> getPackingItems(int tripId) async {
    final rows = await _supabase
        .from('packing_items')
        .select()
        .eq('tripId', tripId)
        .order('id', ascending: false);
    return rows.map((row) => PackingItemModel.fromMap(row)).toList();
  }

  Future<PackingItemModel> addPackingItem(PackingItemModel item) async {
    final data = item.toMap()..remove('id');
    final inserted = await _supabase
        .from('packing_items')
        .insert(data)
        .select()
        .single();
    return PackingItemModel.fromMap(inserted);
  }

  Future<void> updatePackingItem(PackingItemModel item) async {
    if (item.id == null) return;
    final data = item.toMap()..remove('id');
    await _supabase
        .from('packing_items')
        .update(data)
        .eq('id', item.id!);
  }

  Future<void> deletePackingItem(int itemId) async {
    await _supabase
        .from('packing_items')
        .delete()
        .eq('id', itemId);
  }

  Future<List<ExpenseModel>> getExpenses(int tripId) async {
    final rows = await _supabase
        .from('expenses')
        .select()
        .eq('tripId', tripId)
        .order('date', ascending: false)
        .order('id', ascending: false);
    return rows.map((row) => ExpenseModel.fromMap(row)).toList();
  }

  Future<ExpenseModel> addExpense(ExpenseModel expense) async {
    final data = expense.toMap()..remove('id');
    final inserted = await _supabase
        .from('expenses')
        .insert(data)
        .select()
        .single();
    return ExpenseModel.fromMap(inserted);
  }

  Future<void> deleteExpense(int expenseId) async {
    await _supabase
        .from('expenses')
        .delete()
        .eq('id', expenseId);
  }
}