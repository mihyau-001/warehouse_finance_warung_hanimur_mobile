import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';
import '../../core/utils/formatters.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final DatabaseService _db = DatabaseService();
  final _keteranganController = TextEditingController();
  final _nominalController = TextEditingController();
  String _selectedType = 'pendapatan'; // Default type
  bool _isSaving = false;

  // Dialog Add/Edit
  void _showTransactionDialog({String? docId, String? ket, double? nom, String? tipe}) {
    if (docId != null) {
      _keteranganController.text = ket!;
      _nominalController.text = nom!.toInt().toString();
      _selectedType = tipe!;
    } else {
      _keteranganController.clear();
      _nominalController.clear();
      _selectedType = 'pendapatan';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder( // Agar dropdown di dalam dialog bisa update
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text(docId == null ? "Tambah Transaksi" : "Edit Transaksi"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedType,
                items: const [
                  DropdownMenuItem(value: 'pendapatan', child: Text("Pendapatan (+)")),
                  DropdownMenuItem(value: 'pengeluaran', child: Text("Pengeluaran (-)")),
                ],
                onChanged: (val) => setDialogState(() => _selectedType = val!),
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Jenis"),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _keteranganController,
                decoration: const InputDecoration(labelText: "Keterangan", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Nominal (Rp)", border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D1B2A)),
              onPressed: _isSaving ? null : () async {
                if (_keteranganController.text.isEmpty || _nominalController.text.isEmpty) return;

                setState(() => _isSaving = true);
                try {
                  double nominal = double.parse(_nominalController.text);
                  if (docId == null) {
                    await _db.addFinanceTransaction(_selectedType, nominal, _keteranganController.text);
                  } else {
                    await FirebaseFirestore.instance.collection('finance').doc(docId).update({
                      'tipe': _selectedType,
                      'nominal': nominal,
                      'keterangan': _keteranganController.text,
                    });
                  }
                  if (mounted) Navigator.pop(context);
                } finally {
                  if (mounted) setState(() => _isSaving = false);
                }
              },
              child: const Text("Simpan", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Keuangan"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      drawer: const SidebarDrawer(currentPage: "Keuangan"),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.getFinance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String id = docs[index].id;
              String tipe = data['tipe']?.toString().toLowerCase() ?? 'pendapatan';
              double nominal = (data['nominal'] ?? 0).toDouble();
              String ket = data['keterangan'] ?? 'Tanpa Keterangan';
              
              // Format Tanggal
              DateTime tanggal = (data['tanggal'] as Timestamp).toDate();
              String tglFormatted = "${tanggal.day} ${tanggal.month} ${tanggal.year}, ${tanggal.hour}:${tanggal.minute}";

              bool isPendapatan = tipe == 'pendapatan';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isPendapatan ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    child: Icon(
                      isPendapatan ? Icons.add_circle : Icons.remove_circle,
                      color: isPendapatan ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(ket, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(tglFormatted),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${isPendapatan ? '+' : '-'} ${AppFormatters.toRupiah(nominal)}",
                        style: TextStyle(
                          color: isPendapatan ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Menu Edit/Delete
                      PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text("Edit")),
                          const PopupMenuItem(value: 'delete', child: Text("Hapus")),
                        ],
                        onSelected: (val) async {
                          if (val == 'edit') {
                            _showTransactionDialog(docId: id, ket: ket, nom: nominal, tipe: tipe);
                          } else {
                            await FirebaseFirestore.instance.collection('finance').doc(id).delete();
                          }
                        },
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTransactionDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}