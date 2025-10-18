// lib/pages/employee_detail_page.dart
import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../services/api_service.dart';
import 'employee_form_page.dart';

class EmployeeDetailPage extends StatefulWidget {
  
  final Employee employee;

  const EmployeeDetailPage({super.key, required this.employee});

  @override
  State<EmployeeDetailPage> createState() => _EmployeeDetailPageState();
}

class _EmployeeDetailPageState extends State<EmployeeDetailPage> {
  final ApiService _apiService = ApiService();

  // Menyimpan state data pegawai saat ini (bisa berubah setelah edit)
  late Employee _currentEmployee;

  bool _isDataChanged = false;

  @override
  void initState() {
    super.initState();
    _currentEmployee = widget.employee;
  }


  // Navigasi ke Halaman Edit
  void _navigateToEditPage() async {
    // Pindah ke halaman form dengan membawa data pegawai
    final isSuccess = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeeFormPage(employee: _currentEmployee),
      ),
    );

    // Jika halaman form mengembalikan 'true' (artinya edit sukses)
    if (isSuccess == true) {
      _isDataChanged = true; 
      if (mounted) {
        Navigator.pop(context, true); 
      }
    }
  }

  // Logika Hapus Pegawai
  void _deleteEmployee() async {
    try {
      final result = await _apiService.deleteEmployee(_currentEmployee.id);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor:
              result['isSuccess'] == true ? Colors.green : Colors.red,
        ),
      );

      if (result['isSuccess'] == true) {
        // Jika sukses, tutup halaman detail dan kirim sinyal 'true'
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal terhubung: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Dialog Konfirmasi Hapus
  Future<void> _showDeleteConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Anda yakin ingin menghapus data "${_currentEmployee.name}"?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Tutup dialog
                _deleteEmployee(); // Jalankan fungsi hapus
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Saat kembali, kirim nilai _isDataChanged
        Navigator.pop(context, _isDataChanged);
        return false; // Kita handle pop-nya secara manual
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Pegawai'),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Pegawai',
              onPressed: _showDeleteConfirmationDialog,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
          child: Column(
            children: [
              _buildHeaderCard(context),
              const SizedBox(height: 24),
              _buildInfoCard(context),
            ],
          ),
        ),
        // --- Tombol Aksi Utama ---
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _navigateToEditPage,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Data Pegawai'),
        ),
      ),
    );
  }

  // Kartu Header (Avatar, Nama, Jabatan)
  Widget _buildHeaderCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      // Styling dari main.dart
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              child: Icon(
                Icons.person_outline,
                size: 50,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _currentEmployee.name,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              _currentEmployee.role, // Jabatan
              style: textTheme.titleMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Kartu Info (Department, Email, HP)
  Widget _buildInfoCard(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _buildDetailRow(
            context,
            icon: Icons.business_outlined,
            title: 'Bagian (Department)',
            subtitle: _currentEmployee.department,
          ),
          const Divider(indent: 16, endIndent: 16, height: 1),
          _buildDetailRow(
            context,
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: _currentEmployee.email,
          ),
          const Divider(indent: 16, endIndent: 16, height: 1),
          _buildDetailRow(
            context,
            icon: Icons.phone_outlined,
            title: 'Nomor HP',
            subtitle: _currentEmployee.phone,
          ),
        ],
      ),
    );
  }

  // Baris info (Ikon, Judul, Subjudul)
  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(
        title,
        style: textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
      ),
      subtitle: Text(
        subtitle,
        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.normal),
      ),
    );
  }
}
