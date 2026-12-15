/// رقم واتساب الافتراضي بالصيغة الدولية بدون `+`.
const defaultWhatsAppNumber = '201124497981';

/// يوحّد رقم واتساب القادم من إعدادات لوحة التحكم.
String normalizeWhatsAppNumber(String raw) {
  var number = raw.trim().replaceAll(RegExp(r'[^0-9+]'), '');
  if (number.startsWith('+')) {
    number = number.substring(1);
  }
  if (number.startsWith('00')) {
    number = number.substring(2);
  }
  if (number.startsWith('0') && number.length == 11) {
    number = '20${number.substring(1)}';
  }
  return number.isEmpty ? defaultWhatsAppNumber : number;
}
