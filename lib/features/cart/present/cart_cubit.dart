import 'package:flutter_bloc/flutter_bloc.dart';

import '../../products/domain/entities/product_entity.dart';

class CartItem {
  const CartItem({required this.id, required this.name, required this.price, required this.quantity});
  final String id;
  final String name;
  final String price;
  final int quantity;
  CartItem copyWith({int? quantity}) => CartItem(id: id, name: name, price: price, quantity: quantity ?? this.quantity);
}

class CartCubit extends Cubit<List<CartItem>> {
  CartCubit() : super(const []);

  DateTime? _requestedPickupAt;
  DateTime? get requestedPickupAt => _requestedPickupAt;

  void _emitItems(List<CartItem> items) {
    if (items.isEmpty) _requestedPickupAt = null;
    emit(items);
  }

  void _emitCopy() {
    emit([...state]);
  }

  void setRequestedPickupAt(DateTime? value) {
    _requestedPickupAt = value;
    _emitCopy();
  }

  void addProduct(ProductEntity product) {
    final id = product.id.trim().isEmpty ? (product.name.trim().isEmpty ? product.title.trim() : product.name.trim()) : product.id.trim();
    final name = (product.name.trim().isEmpty ? product.title.trim() : product.name.trim());
    final price = product.price.trim();
    final items = [...state];
    final index = items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    } else {
      items.add(CartItem(id: id, name: name, price: price, quantity: 1));
    }
    _emitItems(items);
  }

  int get totalItems => state.fold(0, (sum, e) => sum + e.quantity);

  void removeLast() {
    if (state.isEmpty) return;
    final items = [...state];
    final last = items.last;
    if (last.quantity > 1) {
      items[items.length - 1] = last.copyWith(quantity: last.quantity - 1);
    } else {
      items.removeLast();
    }
    _emitItems(items);
  }

  void increment(String id) {
    final index = state.indexWhere((e) => e.id == id);
    if (index < 0) return;
    setQuantity(id, state[index].quantity + 1);
  }

  void decrement(String id) {
    final index = state.indexWhere((e) => e.id == id);
    if (index < 0) return;
    setQuantity(id, state[index].quantity - 1);
  }

  void setQuantity(String id, int quantity) {
    final items = [...state];
    final index = items.indexWhere((e) => e.id == id);
    if (index < 0) return;
    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: quantity);
    }
    _emitItems(items);
  }

  void removeItem(String id) {
    setQuantity(id, 0);
  }

  String get whatsAppMessage {
    final lines = <String>['طلب من مطعم أسماك الزفر:', 'عدد الأصناف: $totalItems', ''];
    for (final item in state) {
      final price = item.price.isEmpty ? '' : ' — ${item.price}';
      lines.add('${item.quantity}× ${item.name}$price');
    }
    lines.add('');
    final requestedPickupAt = _requestedPickupAt;
    if (requestedPickupAt != null) {
      lines.add(
        'الموعد المطلوب للاستلام: ${formatRequestedPickupAt(requestedPickupAt)}',
      );
    }
    lines.add('السعر تقديري، يرجى تأكيد السعر وساعات العمل قبل التجهيز.');
    return lines.join('\n');
  }

  Uri get whatsAppUri => Uri.parse('https://wa.me/201124497981?text=${Uri.encodeComponent(whatsAppMessage)}');
}

String formatRequestedPickupAt(DateTime value) {
  String twoDigits(int number) {
    return number.toString().padLeft(2, '0');
  }

  return '${value.year}-${twoDigits(value.month)}-${twoDigits(value.day)} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
}
