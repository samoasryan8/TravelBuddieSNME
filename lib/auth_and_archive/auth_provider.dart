import 'package:flutter/material.dart';
import '../models/place_model.dart';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/travel_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider._internal();
  static final AuthProvider instance = AuthProvider._internal();

  final AuthService _authService = AuthService.instance;
  final TravelService _travelService = TravelService.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  List<TripModel> _archivedTrips = [];
  List<PlaceModel> _visitedPlaces = [];

  UserModel? get currentUser => _currentUser;
  int get currentUserId => _currentUser?.id ?? 1;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<TripModel> get archivedTrips => List.unmodifiable(_archivedTrips);
  List<PlaceModel> get visitedPlaces => List.unmodifiable(_visitedPlaces);

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> loadArchiveData() async {
    final uid = currentUserId;
    _archivedTrips = await _travelService.getTrips(uid, isCompleted: true);
    _visitedPlaces = await _travelService.getPlaces(uid, isVisited: true);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.login(email, password);
      if (user == null) {
        _errorMessage = 'Սխալ էլ. փոստ կամ գաղտնաբառ';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = user;
      await loadArchiveData();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Մուտքի սխալ՝ ${e.toString().replaceFirst('Exception: ', '')}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newUser = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
      );

      _currentUser = newUser;
      _archivedTrips = [];
      _visitedPlaces = [];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> updateProfile({
    required String fullName,
    required String email,
  }) async {
    if (_currentUser == null) return null;

    try {
      final updatedUser = await _authService.updateUser(
        UserModel(
          id: _currentUser!.id,
          fullName: fullName,
          email: email,
          password: _currentUser!.password,
        ),
      );
      _currentUser = updatedUser;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<void> removeArchivedTrip(int tripId) async {
    await _travelService.deleteTrip(tripId);
    _archivedTrips.removeWhere((t) => t.id == tripId);
    notifyListeners();
  }

  Future<void> removeVisitedPlace(int placeId) async {
    await _travelService.deletePlace(placeId);
    _visitedPlaces.removeWhere((p) => p.id == placeId);
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _archivedTrips = [];
    _visitedPlaces = [];
    _errorMessage = null;
    notifyListeners();
  }
}