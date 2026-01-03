import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../utils/theme/app_theme.dart';
import '../../data/models/division_model.dart';
import '../../data/services/division_service.dart';

class DivisionManagementScreen extends StatefulWidget {
  const DivisionManagementScreen({super.key});

  @override
  State<DivisionManagementScreen> createState() =>
      _DivisionManagementScreenState();
}

class _DivisionManagementScreenState extends State<DivisionManagementScreen> {
  final DivisionService _service = DivisionService();
  final List<DivisionModel> _divisions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDivisions();
  }

  Future<void> _loadDivisions() async {
    setState(() => _isLoading = true);
    final list = await _service.fetchAllDivisions();
    setState(() {
      _divisions.clear();
      _divisions.addAll(list);
      _isLoading = false;
    });
  }

  void _addOrEditDivision({DivisionModel? current}) {
    final controller = TextEditingController(text: current?.name ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(current == null ? "Tambah Divisi" : "Edit Divisi"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Nama Divisi"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;

              Navigator.pop(context);

              setState(() => _isLoading = true);

              if (current == null) {
                final model = DivisionModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: text,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                final created = await _service.createDivision(model);
                if (created != null) {
                  setState(() => _divisions.add(created));
                }
              } else {
                final updated = DivisionModel(
                  id: current.id,
                  name: text,
                  createdAt: current.createdAt,
                  updatedAt: DateTime.now(),
                );
                final ok = await _service.updateDivision(updated);
                if (ok) {
                  final i = _divisions.indexWhere((e) => e.id == current.id);
                  if (i != -1) setState(() => _divisions[i] = updated);
                }
              }

              setState(() => _isLoading = false);
            },
            child: Text(current == null ? "Tambah" : "Simpan"),
          ),
        ],
      ),
    );
  }

  void _deleteDivision(DivisionModel model) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Divisi?"),
        content: Text("Divisi '${model.name}' akan dihapus."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              final ok = await _service.deleteDivision(model.id);
              if (mounted) {
                if (ok) {
                  setState(
                    () => _divisions.removeWhere((d) => d.id == model.id),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Divisi berhasil dihapus')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        kIsWeb
                            ? 'Fitur hapus tidak tersedia di web. Silakan gunakan aplikasi mobile/desktop.'
                            : 'Gagal menghapus divisi',
                      ),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                }
              }
              setState(() => _isLoading = false);
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  "Kelola Divisi",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => _addOrEditDivision(),
                  icon: const Icon(Icons.add),
                  label: const Text("Tambah Divisi"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _divisions.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (_, i) {
                      final div = _divisions[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            div.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: PopupMenuButton(
                            onSelected: (v) {
                              if (v == 'edit') _addOrEditDivision(current: div);
                              if (v == 'delete') _deleteDivision(div);
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text("Edit"),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text("Hapus"),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
