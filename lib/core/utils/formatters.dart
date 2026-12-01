/// Small pure helpers used by the UI.
abstract final class Formatters {
  /// 1250.0 -> "EGP 1,250"
  static String price(double value) {
    final String digits = value.round().abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    final String sign = value < 0 ? '-' : '';
    return 'EGP $sign$buffer';
  }

  /// 2026-02-14 -> "14 Feb 2026"
  static String date(DateTime date) {
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final String month = months[(date.month - 1).clamp(0, 11)];
    return '${date.day} $month ${date.year}';
  }

  static String initials(String first, String last) {
    final String a = first.trim();
    final String b = last.trim();
    final String left = a.isEmpty ? '' : a[0];
    final String right = b.isEmpty ? '' : b[0];
    final String result = '$left$right'.toUpperCase();
    return result.isEmpty ? 'C' : result;
  }
}
