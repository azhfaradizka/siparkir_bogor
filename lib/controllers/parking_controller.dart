import 'package:flutter/material.dart';
import '../models/parking_model.dart';
import '../services/api_service.dart';

class ParkingController with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ParkingLocationModel> _parkingList = [];
  List<ParkingLocationModel> get parkingList => _parkingList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchParkingLocations() async {
    _isLoading = true;
    notifyListeners();

    final data = await _apiService.getParkingLocations();
    _parkingList = data
        .map((json) => ParkingLocationModel.fromJson(json))
        .toList();

    _isLoading = false;
    notifyListeners();
  }
}