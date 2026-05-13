import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream untuk memantau status login (Auto-login)
  Stream<User?> get userStatus => _auth.authStateChanges();

  // Mendapatkan ID user yang sedang login
  String? get currentUserUid => _auth.currentUser?.uid;

  // --- FUNGSI LOGIN ---
  Future<UserCredential?> login(String input, String password) async {
    try {
      // Logic: Jika input tidak mengandung '@', kita anggap itu username
      // Kita tambahkan domain dummy agar terbaca sebagai email di Firebase
      String email = input.contains('@') ? input : "$input@hanimur.com";

      return await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
    } on FirebaseAuthException catch (e) {
      // Memberikan pesan error yang spesifik di log console
      if (e.code == 'user-not-found') {
        print('Error: User tidak ditemukan.');
      } else if (e.code == 'wrong-password') {
        print('Error: Password salah.');
      }
      rethrow; // Melempar error agar bisa ditangkap oleh try-catch di UI (login_screen)
    } catch (e) {
      print("Error Login Umum: $e");
      return null;
    }
  }

  // --- FUNGSI LOGOUT ---
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print("Error Logout: $e");
    }
  }

  // --- FUNGSI GANTI PASSWORD (Untuk Modul Settings) ---
  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
    } catch (e) {
      print("Error Update Password: $e");
      rethrow;
    }
  }
}