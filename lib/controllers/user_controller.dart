import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class UserController with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  Future<bool> validasiLogin(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _apiService.loginUser(email, password);

    if (result['success']) {
      _currentUser = UserModel.fromJson(result['data']);
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> prosesRegister(
    String nama,
    String email,
    String password,
  ) async {
    _isLoading = true;
    notifyListeners();

    final result = await _apiService.registerUser(nama, email, password);

    _isLoading = false;
    notifyListeners();
    return result['success'];
  }
}