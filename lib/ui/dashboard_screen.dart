import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finance_warehouse_warung_hanimur/ui/reports/reports_screen.dart';
import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart'; // Menggunakan sidebar yang sudah dibuat
import '../../core/utils/formatters.dart'; // Menggunakan formatter rupiah dari core
import 'warehouse/warehouse_screen.dart';
import 'finance/finance_screen.dart';
import 'cashier/cashier_screen.dart';
import '../reports/reports_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseService db = DatabaseService();

    return Scaffold(
      // Tema Gelap Midnight Blue sesuai rancangan Hanimur
      backgroundColor: const Color(0xFF0D1B2A), 
      appBar: AppBar(
        title: const Text("Dashboard Hanimur",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      
      // Memanggil Sidebar eksternal agar sinkron di semua halaman
      drawer: const SidebarDrawer(currentPage: "Dashboard"),

      body: StreamBuilder<QuerySnapshot>(
        stream: db.getFinance(),
        builder: (context, financeSnapshot) {
          return StreamBuilder<QuerySnapshot>(
            stream: db.getProducts(),
            builder: (context, productSnapshot) {
              double totalPendapatan = 0;
              double totalPengeluaran = 0;
              int stokTipisCount = 0;

              // Hitung Statistik Keuangan
              if (financeSnapshot.hasData) {
                for (var doc in financeSnapshot.data!.docs) {
                  Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                  double nominal = (data['nominal'] ?? 0).toDouble();
                  if (data['tipe']?.toString().toLowerCase() == 'pendapatan') {
                    totalPendapatan += nominal;
                  } else if (data['tipe']?.toString().toLowerCase() == 'pengeluaran' || 
                             data['tipe']?.toString().toLowerCase() == 'beban') {
                    totalPengeluaran += nominal;
                  }
                }
              }

              // Hitung Stok yang hampir habis
              if (productSnapshot.hasData) {
                for (var doc in productSnapshot.data!.docs) {
                  Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                  if ((data['jumlahStok'] ?? 0) < 5) {
                    stokTipisCount++;
                  }
                }
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Ringkasan Saldo",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 15),
                    
                    // Card Saldo Utama
                    _buildBalanceCard(
                      "Sisa Saldo",
                      AppFormatters.toRupiah(totalPendapatan - totalPengeluaran),
                      const Color(0xFF1B263B),
                      Icons.account_balance_wallet,
                    ),
                    const SizedBox(height: 15),
                    
                    // Baris Masuk & Keluar
                    Row(
                      children: [
                        Expanded(child: _buildStatCard("Masuk", AppFormatters.toRupiah(totalPendapatan), Colors.green, Icons.arrow_downward)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildStatCard("Keluar", AppFormatters.toRupiah(totalPengeluaran), Colors.red, Icons.arrow_upward)),
                      ],
                    ),

                    const SizedBox(height: 30),
                    const Text("Akses Cepat",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 15),
                    
                    // Grid Menu Navigasi
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      children: [
                        _buildMenuCard(
                          context, "Kasir", "Catat Jual",
                          Icons.point_of_sale, Colors.blue, false,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CashierScreen())),
                        ),
                        _buildMenuCard(
                          context, "Gudang",
                          stokTipisCount > 0 ? "$stokTipisCount Barang Tipis" : "Stok Aman",
                          Icons.inventory_2, Colors.orange, stokTipisCount > 0,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WarehouseScreen())),
                        ),
                        _buildMenuCard(
                          context, "Laporan", "Cek Analitik",
                          Icons.summarize, Colors.teal, false,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen())),
                        ),
                        _buildMenuCard(
                          context, "Keuangan", "Cek Arus Kas",
                          Icons.auto_graph, Colors.green, false,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FinanceScreen())),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- WIDGET DASHBOARD HELPER ---
  Widget _buildBalanceCard(String title, String amount, Color color, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(amount, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          FittedBox(child: Text(amount, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color))),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, String subtitle,
      IconData icon, Color color, bool isAlert, VoidCallback onTap) {
    return Card(
      color: const Color(0xFF1B263B),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: isAlert ? Colors.red : color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(subtitle, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: isAlert ? Colors.red : Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}