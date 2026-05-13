import 'package:finance_warehouse_warung_hanimur/ui/dashboard_screen.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../ui/auth/login_screen.dart';
import '../ui/dashboard/dashboard_screen.dart';
import '../ui/inventory/leftover_screen.dart';
import '../ui/warehouse/warehouse_screen.dart';
import '../ui/finance/finance_screen.dart';
import '../ui/finance/budget_screen.dart';
import '../ui/cashier/cashier_screen.dart';
import '../ui/reports/reports_screen.dart';
import '../ui/shopping/shopping_plan_screen.dart';
import '../ui/settings/settings_screen.dart';

class SidebarDrawer extends StatelessWidget {
  final String currentPage;

  const SidebarDrawer({super.key, this.currentPage = ""});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0D1B2A),
      child: Column(
        children: [
          // Header Sidebar: Identitas Warung Nasi Hanimur
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1B263B)),
            accountName: const Text(
              "Warung Nasi Hanimur",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            accountEmail: const Text("Operational & Finance System"),
            currentAccountPicture: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/logo_finance_hanimur.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.restaurant,
                      size: 40,
                      color: Colors.orange,
                    );
                  },
                ),
              ),
            ),
          ),

          // Menu Navigasi
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.dashboard,
                  title: "Dashboard",
                  isSelected: currentPage == "Dashboard",
                  onTap: () => _navigate(context, const DashboardScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.summarize,
                  title: "Laporan Harian",
                  isSelected: currentPage == "Laporan",
                  onTap: () => _navigate(context, const ReportsScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.assignment,
                  title: "Rencana Belanja",
                  isSelected: currentPage == "Rencana Belanja",
                  onTap: () => _navigate(context, const ShoppingPlanScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.inventory_2,
                  title: "Stok Bahan (Gudang)",
                  isSelected: currentPage == "Stok Bahan",
                  onTap: () => _navigate(context, const WarehouseScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.flatware,
                  title: "Sisa Lauk",
                  isSelected: currentPage == "Sisa Lauk",
                  // Hapus 'const' jika LeftoverScreen menggunakan data dinamis
                  onTap: () => _navigate(context, LeftoverScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.shopping_cart,
                  title: "Kasir (POS)",
                  isSelected: currentPage == "Kasir",
                  onTap: () => _navigate(context, const CashierScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.account_balance_wallet,
                  title: "Keuangan",
                  isSelected: currentPage == "Keuangan",
                  onTap: () => _navigate(context, const FinanceScreen()),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.savings,
                  title: "Anggaran Harian",
                  isSelected: currentPage == "Anggaran",
                  onTap: () => _navigate(context, const BudgetScreen()),
                ),
                const Divider(color: Colors.white10, height: 30),
                _buildMenuItem(
                  context,
                  icon: Icons.settings,
                  title: "Pengaturan",
                  isSelected: currentPage == "Pengaturan",
                  onTap: () => _navigate(context, const SettingsScreen()),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white24, height: 1),
          _buildOwnerProfile(context),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).pop(); 
    if (currentPage == _getTitleFromWidget(screen)) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => screen),
      (route) => false,
    );
  }

  String _getTitleFromWidget(Widget screen) {
    if (screen is DashboardScreen) return "Dashboard";
    if (screen is ReportsScreen) return "Laporan";
    if (screen is ShoppingPlanScreen) return "Rencana Belanja";
    if (screen is WarehouseScreen) return "Stok Bahan";
    if (screen is LeftoverScreen) return "Sisa Lauk";
    if (screen is CashierScreen) return "Kasir";
    if (screen is FinanceScreen) return "Keuangan";
    if (screen is BudgetScreen) return "Anggaran";
    if (screen is SettingsScreen) return "Pengaturan";
    return "";
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.orange : Colors.white70),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
      selected: isSelected,
      selectedTileColor: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildOwnerProfile(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: const CircleAvatar(
        backgroundColor: Colors.blueGrey,
        child: Icon(Icons.person, color: Colors.white),
      ),
      title: const Text(
        "M. Ihya Ulumuddin",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
      ),
      subtitle: const Text("Owner", style: TextStyle(color: Colors.white54, fontSize: 11)),
      trailing: IconButton(
        icon: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
        tooltip: "Logout",
        onPressed: () async {
          await AuthService().logout();
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
        },
      ),
    );
  }
}