import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';

class PosImportScreen extends StatefulWidget {
  const PosImportScreen({super.key});

  @override
  State<PosImportScreen> createState() => _PosImportScreenState();
}

class _PosImportScreenState extends State<PosImportScreen> {
  final DatabaseService _db = DatabaseService();
  bool _isImporting = false;
  final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  // Simulasi Fungsi Import (Nantinya diintegrasikan dengan library Excel/CSV)
  Future<void> _handleImport() async {
    setState(() => _isImporting = true);

    try {
      // Logic: Di sini nantinya kamu panggil FilePicker
      // Untuk demo, kita simulasikan input data pendapatan dari POS
      await Future.delayed(const Duration(seconds: 2)); // Simulasi proses baca file
      
      // Contoh: Menambah total omzet harian ke koleksi finance
      await _db.addFinanceTransaction(
        'pendapatan', 
        4250000, 
        'Import Penjualan POS - ${DateFormat('dd MMM yyyy').format(DateTime.now())}'
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data POS Berhasil Diimport!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal import: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isImporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Import Penjualan POS"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      drawer: const SidebarDrawer(currentPage: "Pengaturan"), // Atau sesuaikan menu sidebar
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Unggah File Penjualan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text("Mendukung format .csv atau .xlsx dari mesin kasir kamu."),
            const SizedBox(height: 30),
            
            // Area Dropzone / Upload Button
            GestureDetector(
              onTap: _isImporting ? null : _handleImport,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.blueAccent, style: BorderStyle.solid, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isImporting ? Icons.sync : Icons.cloud_upload_outlined,
                      size: 60,
                      color: Colors.blueAccent,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isImporting ? "Sedang Memproses..." : "Klik untuk Pilih File",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            const Text(
              "Riwayat Import Terakhir",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // List Riwayat Import dari Finance Collection
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _db.getFinance(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  
                  // Filter hanya yang tipe 'pendapatan' dari POS
                  final posDocs = snapshot.data!.docs.where((doc) {
                    return doc['keterangan'].toString().contains('Import Penjualan POS');
                  }).toList();

                  if (posDocs.isEmpty) return const Text("Belum ada riwayat import.");

                  return ListView.builder(
                    itemCount: posDocs.length,
                    itemBuilder: (context, index) {
                      var data = posDocs[index].data() as Map<String, dynamic>;
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.description, color: Colors.green),
                          title: Text(currencyFormat.format(data['nominal'])),
                          subtitle: Text(data['keterangan']),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}