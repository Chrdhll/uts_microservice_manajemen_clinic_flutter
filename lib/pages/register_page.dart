// lib/pages/register_page.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controllers untuk mengambil teks dari input field
  final _namaStafController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _register() async {
    // Validasi sederhana: pastikan semua field diisi
    if (_namaStafController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      // Menampilkan SnackBar jika ada field kosong
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field harus diisi!'),
          backgroundColor: Colors.orange, // Warna oranye untuk peringatan
        ),
      );
      return; // Hentikan fungsi jika validasi gagal
    }

    // Pastikan widget masih terpasang sebelum setState
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Panggil API register
      final result = await _apiService.register(
        _usernameController.text,
        _passwordController.text,
        _namaStafController.text,
      );

      // Cek lagi jika widget masih terpasang setelah pemanggilan async
      if (!mounted) return;

      // Implementasi alert/snackbar berdasarkan respon API
      if (result['isSuccess'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green, // Hijau untuk sukses
          ),
        );
        Navigator.pop(context); // Kembali ke halaman login jika sukses
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red, // Merah untuk error dari API
          ),
        );
      }
    } catch (e) {
      // Menangani error koneksi atau server
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal terhubung ke server: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // Pastikan untuk selalu matikan loading
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    // Selalu dispose controllers saat halaman ditutup
    _namaStafController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrasi Staf Baru'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header Visual
              Icon(Icons.person_add_alt_1, size: 80, color: primaryColor),
              const SizedBox(height: 20),
              Text(
                'Buat Akun Staf',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              Text(
                'Isi data diri untuk mendaftar',
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // 2. Input Fields
              TextField(
                controller: _namaStafController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap Staf',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 32),

              // 3. Tombol Aksi Utama
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                    onPressed: _register,
                    child: const Text('DAFTAR'),
                  ),
              const SizedBox(height: 16),

              // 4. Aksi Sekunder
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun?'),
                  TextButton(
                    onPressed: () => Navigator.pop(context), // Kembali ke login
                    child: const Text('Login'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
