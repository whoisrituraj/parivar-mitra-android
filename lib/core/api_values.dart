num? apiNumber(Object? value) {
  final number = switch (value) {
    num number => number,
    String text => num.tryParse(text.trim()),
    _ => null,
  };
  return number != null && number.isFinite ? number : null;
}

int? apiId(Object? value) {
  final number = apiNumber(value);
  if (number == null || number <= 0 || number != number.truncate()) return null;
  return number.toInt();
}

String apiMoney(Object? value) {
  final amount = apiNumber(value);
  return amount == null ? '—' : '₹${amount.toStringAsFixed(2)}';
}
