import 'package:intl/intl.dart';

class AppFormatters {
  // Format Rupiah
  static String toRupiah(dynamic number) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  // Format Tanggal Indonesia
  static String formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id').format(date);
  }
}