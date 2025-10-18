import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uts_microservices_alief/screen/register.dart';
// Beri alias 'login_model' untuk menghindari konflik nama class 'Data'
import 'package:uts_microservices_alief/model/model_login.dart' as login_model;
import 'package:uts_microservices_alief/screen/list.dart';

// Pastikan IP ini adalah IP lokal komputer kamu saat ini
const String baseUrl = "http://10.22.9.99:8085/login.php";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _loginUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        body: {
          "email": _emailController.text.trim(),
          "password": _passwordController.text.trim(),
        },
      ).timeout(const Duration(seconds: 60));

      if (mounted) {
        if (response.statusCode == 200) {
          // --- LOGIKA BARU DI SINI ---
          // 1. Decode dulu ke Map biasa
          final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
          
          // 2. Cek manual status 'isSuccess'
          final bool isSuccess = jsonResponse['isSuccess'] ?? false;
          final String message = jsonResponse['message'] ?? 'Terjadi kesalahan';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: isSuccess ? Colors.green : Colors.red,
            ),
          );

          // 3. HANYA JIKA sukses, baru parsing ke model lengkap
          if (isSuccess) {
            // final modelLogin = login_model.ModelLogin.fromJson(jsonResponse); // Parsing tidak wajib jika data user tidak dipakai
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ListPegawaiPage()),
            );
          }
          // Jika tidak sukses, tidak ada yang perlu dilakukan lagi selain menampilkan SnackBar.
          
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Server error: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Tidak dapat terhubung ke server: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.lock_open_rounded,
                  size: 100,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 24),
                const Text(
                  "Selamat Datang",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Masuk untuk melanjutkan",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _loginUser,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('LOGIN', style: TextStyle(fontSize: 18)),
                      ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterPage()),
                    );
                  },
                  child: const Text("Belum punya akun? Daftar di sini"),
                ),
                // Tombol Debug
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ListPegawaiPage()),
                      );
                    },
                    child: const Text("Lihat Data (Debug)"),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

