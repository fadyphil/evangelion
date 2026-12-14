library;

String arabicIndicDigits(int value) {
  final bool negative = value < 0;
  final String digits = value.abs().toString();
  final StringBuffer out = StringBuffer();
  if (negative) out.write('-');
  for (final int unit in digits.codeUnits) {
    out.writeCharCode(_arabicIndicZero + (unit - _asciiZero));
  }
  return out.toString();
}

const int _asciiZero = 0x30;

const int _arabicIndicZero = 0x0660;
