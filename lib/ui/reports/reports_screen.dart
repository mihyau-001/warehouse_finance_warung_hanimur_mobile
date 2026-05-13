import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseService db = DatabaseService();
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    final String today = DateFormat('dd MMMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Harian"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      drawer: const SidebarDrawer(currentPage: "Laporan"), // Pastikan di sidebar sudah diarahkan ke sini
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Ringkasan Hari Ini:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(today, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),

            // 1. Kartu Total Keuangan (Omzet & Pengeluaran)
            StreamBuilder<QuerySnapshot>(
              stream: db.getFinance(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();
                
                double totalMasuk = 0;
                double totalKeluar = 0;

                for (var doc in snapshot.data!.docs) {
                  // Sederhananya kita hitung semua yang ada di collection finance
                  double nominal = (doc['nominal'] as num).toDouble();
                  if (doc['tipe'] == 'pendapatan') {
                    totalMasuk += nominal;
                  } else {
                    totalKeluar += nominal;
                  }
                }

                return Row(
                  children: [
                    _buildStatCard("Omzet", currencyFormat.format(totalMasuk), Colors.green),
                    const SizedBox(width: 10),
                    _buildStatCard("Beban", currencyFormat.format(totalKeluar), Colors.red),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),
            const Text("Sisa Lauk Terakhir:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),

            // 2. Daftar Sisa Lauk (Ringkasan String)
            StreamBuilder<QuerySnapshot>(
              stream: db.getLeftovers(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final docs = snapshot.data!.docs;

                if (docs.isEmpty) return const Text("Tidak ada data sisa lauk.");

                return Column(
                  children: docs.map((doc) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.circle, size: 10, color: Colors.orange),
                    title: Text("${doc['namaMakanan']} - ${doc['jumlah']}"),
                  )).toList(),
                );
              },
            ),

            const SizedBox(height: 30),
            
            // 3. Tombol Aksi Laporan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Logic untuk Generate PDF atau Kirim WA
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Menyiapkan Laporan PDF..."))
                  );
                },
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("EXPORT LAPORAN (PDF)"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            FittedBox(child: Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color))),
          ],
        ),
      ),
    );
  }
}