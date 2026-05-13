import 'package:flutter/material.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import '../../services/auth_service.dart';
import '../../shared/sidebar_drawer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Kontrol untuk Profil
  final _nameController = TextEditingController(text: "Warung Nasi Hanimur");
  final _usernameController = TextEditingController(text: "ihya_hanimur");
  bool _isEditing = false;

  // Kontrol untuk Printer
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _selectedDevice;
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _initBluetooth();
  }

  @override
  void dispose() {
    // AUTO DISCONNECT: Memutuskan koneksi saat keluar dari halaman untuk hemat baterai
    if (_connected) {
      bluetooth.disconnect();
    }
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  // --- LOGIKA PRINTER ---

  void _initBluetooth() async {
    bool? isConnected = await bluetooth.isConnected;
    if (isConnected == true) {
      setState(() => _connected = true);
    } else {
      // AUTO CONNECT: Mencoba terhubung otomatis ke perangkat terakhir yang terpairing
      _autoConnect();
    }
  }

  void _autoConnect() async {
    try {
      List<BluetoothDevice> devices = await bluetooth.getBondedDevices();
      if (devices.isNotEmpty) {
        // Mencoba hubungkan ke perangkat pertama yang tersedia di daftar pairing HP
        _selectedDevice = devices.first;
        _connect();
      }
    } catch (e) {
      debugPrint("Auto Connect gagal: $e");
    }
  }

  void _getDevices() async {
    try {
      List<BluetoothDevice> devices = await bluetooth.getBondedDevices();
      setState(() => _devices = devices);
      if (devices.isEmpty) {
        _showSnackBar("Tidak ada perangkat Bluetooth terpairing", Colors.orange);
      } else {
        _showDeviceSelector();
      }
    } catch (e) {
      _showSnackBar("Error Bluetooth: $e", Colors.red);
    }
  }

  void _showDeviceSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Pilih Printer"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _devices.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: const Icon(Icons.print),
                title: Text(_devices[index].name ?? "Unknown"),
                onTap: () {
                  setState(() => _selectedDevice = _devices[index]);
                  Navigator.pop(context);
                  _connect();
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _connect() {
    if (_selectedDevice != null) {
      bluetooth.connect(_selectedDevice!).then((value) {
        if (mounted) setState(() => _connected = true);
        _showSnackBar("Printer Terhubung!", Colors.green);
      }).catchError((error) {
        if (mounted) setState(() => _connected = false);
        _showSnackBar("Gagal Terhubung: $error", Colors.red);
      });
    }
  }

  void _disconnect() {
    bluetooth.disconnect();
    setState(() => _connected = false);
    _showSnackBar("Printer Terputus", Colors.grey);
  }

  void _cetakStrukContoh() async {
    bool? isConnected = await bluetooth.isConnected;
    if (isConnected == null || !isConnected) {
      _showSnackBar("Printer belum terhubung!", Colors.red);
      return;
    }

    // Header Struk
    bluetooth.printCustom("WARUNG NASI HANIMUR", 2, 1);
    bluetooth.printCustom("Lampung, Indonesia", 0, 1);
    bluetooth.printCustom("-------------------------------", 1, 1);
    bluetooth.printNewLine();

    // Body Struk
    bluetooth.printLeftRight("TANGGAL:", "13/05/2026", 1);
    bluetooth.printLeftRight("ADMIN:", "Ihya", 1);
    bluetooth.printCustom("-------------------------------", 1, 1);
    bluetooth.printCustom("DAFTAR BELANJA:", 1, 0);
    bluetooth.printLeftRight("Beras Hanimur", "10 Kg", 1);
    bluetooth.printLeftRight("Ayam Potong", "5 Ekor", 1);
    
    // Footer
    bluetooth.printCustom("-------------------------------", 1, 1);
    bluetooth.printNewLine();
    bluetooth.printCustom("Terima Kasih", 1, 1);
    
    // Feed & Cut
    bluetooth.printNewLine();
    bluetooth.printNewLine();
    bluetooth.paperCut();
    
    _showSnackBar("Perintah cetak dikirim!", Colors.blue);
  }

  // --- LOGIKA KEAMANAN ---

  void _showChangePasswordDialog() {
    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Ganti Password"),
        content: TextField(
          controller: passController,
          obscureText: true,
          decoration: const InputDecoration(labelText: "Password Baru"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (passController.text.length < 6) {
                _showSnackBar("Minimal 6 karakter", Colors.red);
                return;
              }
              await AuthService().updatePassword(passController.text);
              if (mounted) {
                Navigator.pop(context);
                _showSnackBar("Password Berhasil Diganti", Colors.green);
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: color),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengaturan System"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      drawer: const SidebarDrawer(currentPage: "Pengaturan"),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader("Profil Warung & Akun"),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.store, color: Colors.blue),
                    title: const Text("Nama Warung"),
                    subtitle: _isEditing 
                      ? TextField(controller: _nameController) 
                      : Text(_nameController.text),
                  ),
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.blue),
                    title: const Text("Username Login"),
                    subtitle: _isEditing 
                      ? TextField(controller: _usernameController) 
                      : Text(_usernameController.text),
                  ),
                  const Divider(),
                  TextButton(
                    onPressed: () {
                      setState(() => _isEditing = !_isEditing);
                      if (!_isEditing) {
                        _showSnackBar("Profil Berhasil Diperbarui", Colors.green);
                      }
                    },
                    child: Text(_isEditing ? "SIMPAN PERUBAHAN" : "EDIT PROFIL"),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          _buildSectionHeader("Perangkat Keras"),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.print, color: Colors.orange),
                    title: const Text("Printer Thermal Bluetooth"),
                    subtitle: Text(_connected 
                      ? "Terhubung ke: ${_selectedDevice?.name ?? 'Printer'}" 
                      : "Status: Belum Terhubung"),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _connected ? Colors.red.shade100 : null
                      ),
                      onPressed: _connected ? _disconnect : _getDevices,
                      child: Text(_connected ? "PUTUS" : "CARI"),
                    ),
                  ),
                  if (_connected)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.print),
                          label: const Text("TEST CETAK STRUK"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green, 
                            foregroundColor: Colors.white
                          ),
                          onPressed: _cetakStrukContoh,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          _buildSectionHeader("Keamanan"),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock, color: Colors.redAccent),
                  title: const Text("Ganti Password"),
                  onTap: _showChangePasswordDialog,
                ),
                const ListTile(
                  leading: Icon(Icons.info_outline, color: Colors.grey),
                  title: Text("Versi Aplikasi"),
                  subtitle: Text("v1.0.0 (Production)"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14, 
          fontWeight: FontWeight.bold, 
          color: Color(0xFF1B263B)
        ),
      ),
    );
  }
}