import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';
import '../../core/utils/formatters.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  final DatabaseService _db = DatabaseService();
  
  // State untuk pilihan barang
  String? _selectedProductId;
  String? _selectedProductName;
  int _selectedProductPrice = 0;
  int _selectedProductStock = 0;

  final _quantityController = TextEditingController();
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    // Hitung total harga otomatis
    int qty = int.tryParse(_quantityController.text) ?? 0;
    int total = _selectedProductPrice * qty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Kasir Hanimur"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      // PASTIKAN SidebarDrawer dipanggil dengan currentPage yang benar
      drawer: const SidebarDrawer(currentPage: "Kasir"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Pilih Barang dari Gudang", 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            
            // DROPDOWN AMBIL DARI FIREBASE
            StreamBuilder<QuerySnapshot>(
              stream: _db.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Text("Gudang Kosong. Isi stok dulu!", style: TextStyle(color: Colors.red));
                }

                return DropdownButtonFormField<String>(
                  isExpanded: true,
                  hint: const Text("Pilih Barang"),
                  value: _selectedProductId,
                  items: snapshot.data!.docs.map((doc) {
                    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                    return DropdownMenuItem<String>(
                      value: doc.id,
                      child: Text("${data['namaBarang']} (Stok: ${data['jumlahStok']})"),
                      onTap: () {
                        _selectedProductName = data['namaBarang'];
                        _selectedProductPrice = (data['hargaSatuan'] ?? 0).toInt();
                        _selectedProductStock = (data['jumlahStok'] ?? 0).toInt();
                      },
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedProductId = val),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),
            
            // INPUT JUMLAH
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              onChanged: (val) => setState(() {}),
              decoration: const InputDecoration(
                labelText: "Jumlah Beli",
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.shopping_basket)
              ),
            ),
            
            const SizedBox(height: 30),
            
            // DETAIL HARGA
            if (_selectedProductId != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Harga Satuan:"),
                        Text(AppFormatters.toRupiah(_selectedProductPrice.toDouble())),
                      ],
                    ),
                    const Divider(height: 30),
                    const Text("Total Pembayaran", style: TextStyle(color: Colors.grey)),
                    Text(
                      AppFormatters.toRupiah(total.toDouble()),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
              ),
            
            const SizedBox(height: 40),
            
            // TOMBOL PROSES
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D1B2A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: (_isProcessing || _selectedProductId == null || total == 0) 
                  ? null 
                  : _prosesTransaksi,
                child: _isProcessing 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("PROSES TRANSAKSI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LOGIKA TRANSAKSI
  void _prosesTransaksi() async {
    int qty = int.parse(_quantityController.text);

    if (qty > _selectedProductStock) {
      _showSnackBar("Stok tidak cukup!", Colors.red);
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // 1. Kurangi Stok
      await _db.updateStock(_selectedProductId!, _selectedProductStock - qty);

      // 2. Catat Keuangan
      double totalHarga = (_selectedProductPrice * qty).toDouble();
      await _db.addFinanceTransaction(
        'pendapatan', 
        totalHarga, 
        "Penjualan: $_selectedProductName ($qty pcs)"
      );

      _showSnackBar("Transaksi Berhasil!", Colors.green);
      
      // Reset Form
      setState(() {
        _selectedProductId = null;
        _quantityController.clear();
      });

    } catch (e) {
      _showSnackBar("Gagal: $e", Colors.red);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }
}