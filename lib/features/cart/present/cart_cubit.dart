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
    emit(items);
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
    emit(items);
  }

  String get whatsAppMessage {
    final lines = <String>['طلب من مطعم أسماك الزفر:', 'عدد الأصناف: $totalItems', ''];
    for (final item in state) {
      final price = item.price.isEmpty ? '' : ' — ${item.price}';
      lines.add('${item.quantity}× ${item.name}$price');
    }
    lines.add('');
    lines.add('السعر تقديري، يرجى تأكيد السعر وساعات العمل قبل التجهيز.');
    return lines.join('\n');
  }

  Uri get whatsAppUri => Uri.parse('https://wa.me/201124497981?text=${Uri.encodeComponent(whatsAppMessage)}');
}
