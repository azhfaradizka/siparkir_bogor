import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/reservation_model.dart';

class ReservationController with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  ReservationModel? _currentReservation;
  ReservationModel? get currentReservation => _currentReservation;

  Future<bool> buatReservasi({
    required int userId,
    required int lokasiId,
    required String platNomor,
    required int durasi,
    required String jamMulai,
    required String tanggalReservasi,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _apiService.createReservation(
        userId: userId,
        lokasiId: lokasiId,
        platNomor: platNomor,
        durasi: durasi,
        jamMulai: jamMulai,
        tanggalReservasi: tanggalReservasi,
      );

      if (result['success']) {
        if (result['data'] != null) {
          _currentReservation = ReservationModel.fromJson(result['data']);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        print("Gagal Reservasi: ${result['message']}");
      }
    } catch (e) {
      print("Error controller: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> selesaikanParkir(int reservasiId) async {
    _isLoading = true;
    notifyListeners();

    bool success = await _apiService.finishReservation(reservasiId);

    if (success) {
      _currentReservation = null; 
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }
}