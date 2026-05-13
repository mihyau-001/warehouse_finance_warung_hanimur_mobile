import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final DatabaseService _db = DatabaseService();
  final _keteranganController = TextEditingController();
  final _jumlahController = TextEditingController();
  final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  // Fungsi untuk memunculkan Dialog Tambah/Edit
  void _showBudgetDialog({String? docId, String? currentKet, int? currentJml}) {
    if (docId != null) {
      _keteranganController.text = currentKet!;
      _jumlahController.text = currentJml.toString();
    } else {
      _keteranganController.clear();
      _jumlahController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docId == null ? "Tambah Anggaran" : "Edit Anggaran"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _keteranganController,
              decoration: const InputDecoration(labelText: "Keterangan (Contoh: Beli Gas)"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Jumlah (Rp)"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              String ket = _keteranganController.text;
              int jml = int.tryParse(_jumlahController.text) ?? 0;

              if (ket.isNotEmpty && jml > 0) {
                if (docId == null) {
                  await _db.addBudget(ket, jml);
                } else {
                  // Tambahkan fungsi update di database_service jika perlu
                  await FirebaseFirestore.instance.collection('budgets').doc(docId).update({
                    'keterangan': ket,
                    'jumlah': jml,
                  });
                }
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Anggaran Harian"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      drawer: const SidebarDrawer(currentPage: "Anggaran"),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.getBudgets(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada anggaran hari ini."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String id = docs[index].id;
              String keterangan = data['keterangan'] ?? '';
              int jumlah = data['jumlah'] ?? 0;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.outbound, color: Colors.white),
                  ),
                  title: Text(keterangan, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(currencyFormat.format(jumlah)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showBudgetDialog(docId: id, currentKet: keterangan, currentJml: jumlah),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await FirebaseFirestore.instance.collection('budgets').doc(id).delete();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBudgetDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
    );
  }
}