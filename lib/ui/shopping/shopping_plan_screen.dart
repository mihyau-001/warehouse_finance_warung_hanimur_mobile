import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';

class ShoppingPlanScreen extends StatefulWidget {
  const ShoppingPlanScreen({super.key});

  @override
  State<ShoppingPlanScreen> createState() => _ShoppingPlanScreenState();
}

class _ShoppingPlanScreenState extends State<ShoppingPlanScreen> {
  final DatabaseService _db = DatabaseService();
  final _namaController = TextEditingController();
  final _qtyController = TextEditingController();
  bool _isSaving = false;

  // Dialog untuk Tambah/Edit Rencana
  void _showPlanDialog({String? docId, String? currentNama, int? currentQty}) {
    if (docId != null) {
      _namaController.text = currentNama!;
      _qtyController.text = currentQty.toString();
    } else {
      _namaController.clear();
      _qtyController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(docId == null ? "Tambah Rencana Belanja" : "Edit Rencana"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: "Nama Bahan",
                hintText: "Contoh: Ayam, Beras, Cabai",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Estimasi Qty (Jumlah)",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Batal", style: TextStyle(color: Colors.grey))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D1B2A)),
            onPressed: _isSaving ? null : () async {
              String nama = _namaController.text.trim();
              int qty = int.tryParse(_qtyController.text) ?? 0;

              if (nama.isEmpty || qty <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data tidak valid!"))
                );
                return;
              }

              setState(() => _isSaving = true);
              try {
                if (docId == null) {
                  // Memanggil fungsi dari DatabaseService yang sudah fiks
                  await _db.addShoppingPlan(nama, qty);
                } else {
                  await FirebaseFirestore.instance
                      .collection('shopping_plans')
                      .doc(docId)
                      .update({
                    'namaBarang': nama,
                    'estimasiQty': qty,
                  });
                }
                if (mounted) Navigator.pop(context);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)
                  );
                }
              } finally {
                if (mounted) setState(() => _isSaving = false);
              }
            },
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Rencana Belanja"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      drawer: const SidebarDrawer(currentPage: "Rencana Belanja"),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.getShoppingPlans(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Terjadi kesalahan koneksi"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("Belum ada rencana belanja harian."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String id = docs[index].id;
              String namaBarang = data['namaBarang'] ?? '';
              int qty = data['estimasiQty'] ?? 0;
              bool isRealized = data['isRealized'] ?? false;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isRealized ? Colors.green : Colors.blueAccent,
                    child: Icon(
                      isRealized ? Icons.check : Icons.shopping_cart, 
                      color: Colors.white
                    ),
                  ),
                  title: Text(
                    namaBarang, 
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: isRealized ? TextDecoration.lineThrough : null,
                      color: isRealized ? Colors.grey : Colors.black87,
                    )
                  ),
                  subtitle: Text("Kebutuhan: $qty Unit"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Tandai Selesai (Toggle isRealized)
                      IconButton(
                        icon: Icon(
                          isRealized ? Icons.undo : Icons.check_circle_outline,
                          color: isRealized ? Colors.grey : Colors.green,
                        ),
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('shopping_plans')
                              .doc(id)
                              .update({'isRealized': !isRealized});
                        },
                      ),
                      // Tombol Edit
                      if (!isRealized)
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showPlanDialog(
                            docId: id, 
                            currentNama: namaBarang, 
                            currentQty: qty
                          ),
                        ),
                      // Tombol Hapus
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () async {
                          bool confirm = await showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Hapus?"),
                              content: const Text("Yakin ingin menghapus item ini?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Batal")),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Hapus")),
                              ],
                            )
                          ) ?? false;
                          if (confirm) {
                            await FirebaseFirestore.instance.collection('shopping_plans').doc(id).delete();
                          }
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
        onPressed: () => _showPlanDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _qtyController.dispose();
    super.dispose();
  }
}