import 'package:flutter/material.dart';
import 'package:uts_microservices_alief/model/model_pegawai.dart';
import 'package:uts_microservices_alief/api_service.dart';

class FormPegawaiPage extends StatefulWidget {
  final Datum? pegawai;
  final bool isEdit;

  const FormPegawaiPage({super.key, this.pegawai, this.isEdit = false});

  @override
  _FormPegawaiPageState createState() => _FormPegawaiPageState();
}

class _FormPegawaiPageState extends State<FormPegawaiPage> {
  final _formKey = GlobalKey<FormState>();
  // --- CONTROLLER DISESUAIKAN DENGAN MODEL KLINIK ---
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.pegawai != null) {
      // --- MENGISI FORM DARI MODEL YANG BENAR ---
      _nameController.text = widget.pegawai!.name;
      _roleController.text = widget.pegawai!.role;
      _phoneController.text = widget.pegawai!.phone;
      _emailController.text = widget.pegawai!.email;
      _departmentController.text = widget.pegawai!.department;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return; // Jika form tidak valid, stop eksekusi
    }

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> result;
      if (widget.isEdit && widget.pegawai != null) {
        // --- MEMANGGIL API EDIT DENGAN PARAMETER YANG BENAR ---
        result = await ApiService.editPegawai(
          widget.pegawai!.id, // ID pegawai yang akan diubah
          _nameController.text,
          _roleController.text,
          _phoneController.text,
          _emailController.text,
          _departmentController.text,
        );
      } else {
        // --- MEMANGGIL API TAMBAH DENGAN PARAMETER YANG BENAR ---
        result = await ApiService.addPegawai(
          _nameController.text,
          _roleController.text,
          _phoneController.text,
          _emailController.text,
          _departmentController.text,
        );
      }

      if (mounted) {
        final message = result['message'] ?? 'Terjadi kesalahan';
        final isSuccess = result['isSuccess'] == true;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isSuccess ? Colors.green : Colors.red,
          ),
        );

        if (isSuccess) {
          Navigator.pop(context, true); // Kirim sinyal 'true' untuk refresh halaman list
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteData() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Yakin ingin menghapus data "${widget.pegawai?.name}"?'), // Sesuaikan dengan field 'name'
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm && widget.pegawai != null) {
       setState(() => _isLoading = true);
      try {
        final result = await ApiService.deletePegawai(widget.pegawai!.id);
        if(mounted) {
          final isSuccess = result['isSuccess'] == true;
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(result['message'] ?? 'Terjadi kesalahan'),
            backgroundColor: isSuccess ? Colors.green : Colors.red,
          ));
          if (isSuccess) {
            // Pop dua kali untuk kembali ke halaman list
            Navigator.of(context).pop(true);
          }
        }
      } catch (e) {
         if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error Koneksi: $e')));
        }
      } finally {
        if(mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Pegawai' : 'Tambah Pegawai'),
        actions: [
          if (widget.isEdit)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Hapus Data',
              onPressed: _isLoading ? null : _deleteData,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- UI FORM DISESUAIKAN DENGAN MODEL KLINIK ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roleController,
                decoration: const InputDecoration(labelText: 'Jabatan (Role)', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Jabatan wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Nomor HP', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Nomor HP wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Email wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(labelText: 'Departemen', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Departemen wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: _submitForm,
                      child: Text(widget.isEdit ? 'UPDATE' : 'SIMPAN'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

