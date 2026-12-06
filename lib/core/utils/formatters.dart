import 'package:intl/intl.dart';

class SareeFormatters {
  static final NumberFormat _sypFormat = NumberFormat('#,##0', 'en_US');

  static String formatSyp(num amount) {
    return '${_sypFormat.format(amount)} ل.س';
  }
}