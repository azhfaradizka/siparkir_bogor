import 'dart:convert';
import 'package:http/http.dart' as http;

const String _baseUrl = 'http://127.0.0.1:8000/api';

class ApiService {
  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    final uri = Uri.parse('$_baseUrl/login');
    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': body['user']};
      } else {
        return {'success': false, 'message': body['message'] ?? 'Login gagal'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> registerUser(
    String name,
    String email,
    String password,
  ) async {
    final uri = Uri.parse('$_baseUrl/register');
    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': 'Registrasi Berhasil'};
      } else {
        return {'success': false, 'message': body['message'].toString()};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<List<dynamic>> getParkingLocations() async {
    final uri = Uri.parse('$_baseUrl/lokasi');
    try {
      final response = await http.get(
        uri,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['data'];
      }
      return [];
    } catch (e) {
      print("Error get lokasi: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>> createReservation({
    required int userId,
    required int lokasiId,
    required String platNomor,
    required int durasi,
    required String jamMulai,
    required String tanggalReservasi,
  }) async {
    final uri = Uri.parse('$_baseUrl/reservasi');
    try {
      final bodyRequest = jsonEncode({
        'user_id': userId,
        'lokasi_id': lokasiId,
        'plat_nomor': platNomor,
        'jam_mulai': jamMulai,
        'durasi': durasi,
        'tanggal_reservasi': tanggalReservasi,
      });

      print("Sending Reservasi: $bodyRequest");

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: bodyRequest,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 ||
          (response.statusCode == 200 && body['status'] == 'success')) {
        return {'success': true, 'data': body['data']};
      } else {
        return {'success': false, 'message': body['message'].toString()};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<bool> finishReservation(int reservasiId) async {
    final uri = Uri.parse('$_baseUrl/reservasi/selesai');
    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'reservasi_id': reservasiId}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return true;
      } else {
        print("Gagal Selesai: ${body['message']}");
        return false;
      }
    } catch (e) {
      print("Error finish: $e");
      return false;
    }
  }

  Future<List<dynamic>> getHistory(int userId) async {
    final uri = Uri.parse('$_baseUrl/history?user_id=$userId');
    try {
      final response = await http.get(uri, headers: {'Accept': 'application/json'});
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['data'];
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}