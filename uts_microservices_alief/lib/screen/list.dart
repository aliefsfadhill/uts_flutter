import 'package:flutter/material.dart';
import 'package:uts_microservices_alief/model/model_pegawai.dart';
import 'package:uts_microservices_alief/api_service.dart';
import 'package:uts_microservices_alief/screen/form.dart';
import 'package:uts_microservices_alief/screen/login.dart';

class ListPegawaiPage extends StatefulWidget {
  const ListPegawaiPage({super.key});

  @override
  _ListPegawaiPageState createState() => _ListPegawaiPageState();
}

class _ListPegawaiPageState extends State<ListPegawaiPage> {
  List<Datum> _pegawaiList = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadPegawai();
  }

  Future<void> _loadPegawai() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Menggunakan ModelPegawai sesuai nama class di file model
      ModelPegawai response = await ApiService.getPegawai();
      if (mounted) {
        setState(() {
          if (response.isSuccess) {
            _pegawaiList = response.data;
          } else {
            _pegawaiList = [];
            _errorMessage = response.message;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _deletePegawai(String id, String nama) async {
    bool confirm = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus Data'),
            content: Text('Yakin ingin menghapus pegawai bernama $nama?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Hapus', style: TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      try {
        final result = await ApiService.deletePegawai(id);
        if (mounted) {
          final isSuccess = result['isSuccess'] == true || result['success'] == true;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(result['message'] ?? 'Terjadi kesalahan'),
            backgroundColor: isSuccess ? Colors.green : Colors.red,
          ));
          if (isSuccess) {
            _loadPegawai(); // Refresh data setelah berhasil hapus
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  void _logout() {
    // Kembali ke halaman login dan hapus semua halaman sebelumnya
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  // Fungsi untuk navigasi ke form dan auto-refresh
  void _navigateToForm({Datum? pegawai}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormPegawaiPage(
          pegawai: pegawai,
          isEdit: pegawai != null,
        ),
      ),
    );

    // Jika form ditutup dengan sinyal 'true', refresh data
    if (result == true) {
      _loadPegawai();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pegawai Klinik'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadPegawai),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    if (_pegawaiList.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada data pegawai.\nKetuk tombol + untuk menambah data baru.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPegawai,
      child: ListView.builder(
        itemCount: _pegawaiList.length,
        itemBuilder: (context, index) {
          Datum pegawai = _pegawaiList[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(pegawai.name.isNotEmpty ? pegawai.name[0].toUpperCase() : '-'),
              ),
              title: Text(pegawai.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Jabatan: ${pegawai.role}'),
                  Text('Email: ${pegawai.email}'),
                  Text('Departemen: ${pegawai.department}'),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blueAccent),
                    onPressed: () => _navigateToForm(pegawai: pegawai),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _deletePegawai(pegawai.id, pegawai.name),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

