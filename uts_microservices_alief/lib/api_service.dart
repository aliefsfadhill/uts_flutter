import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:uts_microservices_alief/model/model_pegawai.dart';

class ApiService {
  // Pastikan IP ini adalah IP lokal komputer kamu
  static const String baseUrl = 'http://10.22.9.99:8085';
  static const Duration timeoutDuration = Duration(seconds: 60);

  // GET ALL PEGAWAI
  static Future<ModelPegawai> getPegawai() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_pegawai.php'))
          .timeout(timeoutDuration);
      if (response.statusCode == 200) {
        return modelPegawaiFromJson(response.body);
      } else {
        throw Exception('Gagal memuat data. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server: $e');
    }
  }

  // ADD PEGAWAI
  static Future<Map<String, dynamic>> addPegawai(
      String name, String role, String phone, String email, String department) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tambah_pegawai.php'),
        body: {
          'name': name,
          'role': role,
          'phone': phone,
          'email': email,
          'department': department,
        },
      ).timeout(timeoutDuration);
      return json.decode(response.body);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Tidak dapat terhubung saat menambah data: $e'};
    }
  }

  // EDIT PEGAWAI
  static Future<Map<String, dynamic>> editPegawai(
      String id, String name, String role, String phone, String email, String department) async {
    try {
      final response = await http.post(
        // URL diarahkan ke file edit_pegawai.php
        Uri.parse('$baseUrl/edit_pegawai.php'),
        body: {
          'id': id,
          'name': name,
          'role': role,
          'phone': phone,
          'email': email,
          'department': department,
        },
      ).timeout(timeoutDuration);
      return json.decode(response.body);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Tidak dapat terhubung saat mengubah data: $e'};
    }
  }

  // DELETE PEGAWAI
  static Future<Map<String, dynamic>> deletePegawai(String id) async {
    try {
      final response = await http.post(
        // URL diarahkan ke file hapus_pegawai.php
        Uri.parse('$baseUrl/hapus_pegawai.php'),
        body: {'id': id},
      ).timeout(timeoutDuration);
      return json.decode(response.body);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Tidak dapat terhubung saat menghapus data: $e'};
    }
  }
}

