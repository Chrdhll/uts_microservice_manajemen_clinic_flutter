// lib/pages/employee_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uts_microservice_manajemen_clinic_flutter/consts/app_cosntants.dart';
import '../models/employee_model.dart';
import '../services/api_service.dart';

class EmployeeFormPage extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormPage({super.key, this.employee});

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Controllers untuk setiap field
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  // Variabel untuk menampung nilai dropdown
  String? _selectedRole;
  String? _selectedDepartment;

  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();

    _isEditMode = widget.employee != null;

    // Inisialisasi controllers dengan data yang ada jika ini mode Edit
    _nameController = TextEditingController(
      text: _isEditMode ? widget.employee!.name : '',
    );
    _phoneController = TextEditingController(
      text: _isEditMode ? widget.employee!.phone : '',
    );
    _emailController = TextEditingController(
      text: _isEditMode ? widget.employee!.email : '',
    );
    _selectedRole = _isEditMode ? widget.employee!.role : null;
    _selectedDepartment = _isEditMode ? widget.employee!.department : null;
  }

  @override
  void dispose() {
    // Selalu dispose controllers
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    // 1. Validasi form
    if (_formKey.currentState!.validate()) {
      if (!mounted) return;
      setState(() => _isLoading = true);

      try {
        // 2. Buat objek Employee baru dari data form
        final employeeData = Employee(
          id: _isEditMode ? widget.employee!.id : 0, 
          name: _nameController.text,
          phone: _phoneController.text,
          email: _emailController.text,
          role: _selectedRole!, 
          department: _selectedDepartment!,
        );

        // 3. Kirim ke API (Edit atau Tambah)
        final result =
            _isEditMode
                ? await _apiService.editEmployee(employeeData)
                : await _apiService.addEmployee(employeeData);

        if (!mounted) return;

        // 4. Tampilkan Snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor:
                result['isSuccess'] == true ? Colors.green : Colors.red,
          ),
        );

        if (result['isSuccess'] == true) {
          // Kirim 'true' kembali ke halaman list agar list di-refresh
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal terhubung ke server: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (!mounted) return;
        setState(() => _isLoading = false);
      }
    } else {
      // Tampilkan snackbar jika validasi gagal
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi semua field yang wajib diisi.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Pegawai' : 'Tambah Pegawai Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Field Nama ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap Pegawai',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                textCapitalization: TextCapitalization.words,
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Nama tidak boleh kosong'
                            : null,
              ),
              const SizedBox(height: 16),

              // --- Dropdown Role ---
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items:
                    AppConstants.roles.map((String role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(role),
                      );
                    }).toList(),
                onChanged: (newValue) {
                  setState(() => _selectedRole = newValue);
                },
                decoration: const InputDecoration(
                  labelText: 'Jabatan (Role)',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                validator:
                    (value) => (value == null) ? 'Jabatan harus dipilih' : null,
              ),
              const SizedBox(height: 16),

              // --- Dropdown Department ---
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                items:
                    AppConstants.departments.map((String dept) {
                      return DropdownMenuItem<String>(
                        value: dept,
                        child: Text(dept),
                      );
                    }).toList(),
                onChanged: (newValue) {
                  setState(() => _selectedDepartment = newValue);
                },
                decoration: const InputDecoration(
                  labelText: 'Bagian (Department)',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                validator:
                    (value) => (value == null) ? 'Bagian harus dipilih' : null,
              ),
              const SizedBox(height: 16),

              // --- Field Email ---
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Email tidak boleh kosong';
                  // Validasi email sederhana
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value))
                    return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // --- Field Nomor HP ---
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Nomor HP tidak boleh kosong'
                            : null,
              ),
              const SizedBox(height: 32),

              // --- Tombol Submit ---
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: Icon(
                      _isEditMode ? Icons.save_as_outlined : Icons.add_task,
                    ),
                    label: Text(
                      _isEditMode ? 'SIMPAN PERUBAHAN' : 'TAMBAH PEGAWAI',
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
