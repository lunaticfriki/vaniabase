const _minus = '−';

String _groupThousands(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String _sign(int cents, {required bool signed}) {
  if (cents < 0) return _minus;
  if (signed && cents > 0) return '+';
  return '';
}

String formatMoneyUtil(int cents, {bool signed = false}) {
  final abs = cents.abs();
  final units = _groupThousands(abs ~/ 100);
  final decimals = (abs % 100).toString().padLeft(2, '0');
  return '${_sign(cents, signed: signed)}$units,$decimals €';
}

String formatMoneyCompactUtil(int cents, {bool signed = false}) {
  final abs = cents.abs();
  final sign = _sign(cents, signed: signed);
  final units = abs / 100;
  if (units >= 1000000) {
    return '$sign${_oneDecimal(units / 1000000)}M';
  }
  if (units >= 10000) return '$sign${(units / 1000).round()}k';
  if (units >= 1000) return '$sign${_oneDecimal(units / 1000)}k';
  return '$sign${units.round()}';
}

String _oneDecimal(double value) {
  final text = value.toStringAsFixed(1).replaceAll('.', ',');
  return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
}

String formatAmountInputUtil(int cents) {
  final abs = cents.abs();
  final text = '${abs ~/ 100},${(abs % 100).toString().padLeft(2, '0')}';
  return cents < 0 ? '-$text' : text;
}
