import 'package:intl/intl.dart';

class VetFormatters {
  static final _date = DateFormat('dd/MM/yyyy');
  static final _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final _time = DateFormat('HH:mm');

  static String date(DateTime? dt) => dt == null ? '—' : _date.format(dt);
  static String dateTime(DateTime? dt) =>
      dt == null ? '—' : _dateTime.format(dt);
  static String time(DateTime? dt) => dt == null ? '—' : _time.format(dt);

  static String weight(double? kg) =>
      kg == null ? '—' : '${kg.toStringAsFixed(kg % 1 == 0 ? 0 : 2)} kg';

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  static String cleanDigits(String value) =>
      value.replaceAll(RegExp(r'[^0-9]'), '');

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
