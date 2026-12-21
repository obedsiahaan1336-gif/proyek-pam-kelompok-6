import 'package:flutter/material.dart';

import '../../services/api_client.dart';

class ManageSpecializationsScreen extends StatefulWidget {
  const ManageSpecializationsScreen({super.key});

  @override
  State<ManageSpecializationsScreen> createState() =>
      _ManageSpecializationsScreenState();
}

class _ManageSpecializationsScreenState
    extends State<ManageSpecializationsScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  List<dynamic> _specializations = [];

  @override
  void initState() {
    super.initState();
    _fetchSpecializations();
  }

  Future<void> _fetchSpecializations() async {
    setState(() => _isLoading = true);
    try {
      final res = await _apiClient.get('/admin/specializations');
      setState(() {
        _specializations = res as List<dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showFormDialog({Map<String, dynamic>? spec}) {
    final nameController =
        TextEditingController(text: spec != null ? spec['name'] : '');
    final descController = TextEditingController(
        text: spec != null ? (spec['description'] ?? '') : '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(spec == null ? 'Tambah Poliklinik' : 'Ubah Poliklinik'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Spesialisasi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;

              final payload = {
                'name': name,
                'description': descController.text.trim(),
              };

              try {
                if (spec == null) {
                  await _apiClient.post('/admin/specializations', payload);
                } else {
                  await _apiClient.put(
                      '/admin/specializations/${spec['id']}', payload);
                }
                if (mounted) Navigator.pop(context);
                _fetchSpecializations();
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal: $e')),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Poliklinik'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchSpecializations,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _specializations.length,
                itemBuilder: (context, index) {
                  final spec = _specializations[index];
                  final isActive = spec['is_active'] == true || spec['is_active'] == 1;

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            isActive ? Colors.teal.shade100 : Colors.grey.shade200,
                        child: Icon(
                          Icons.local_hospital,
                          color: isActive ? Colors.teal : Colors.grey,
                        ),
                      ),
                      title: Text(
                        spec['name'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration:
                              isActive ? null : TextDecoration.lineThrough,
                        ),
                      ),
                      subtitle: Text(spec['description'] ?? 'Tidak ada deskripsi'),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showFormDialog(spec: spec),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
