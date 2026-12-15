import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/whatsapp_number.dart';
import '../../../core/utils/whatsapp_template.dart';
import '../../products/domain/entities/product_entity.dart';

class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
  });
  final String id;
  final String name;
  final String price;
  final int quantity;

  num? get unitPrice {
    final value = price.replaceAll(',', '').trim();
    if (value.isEmpty) return null;
    final parsed = num.tryParse(value);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  num get unitTotal => (unitPrice ?? 0) * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    id: id,
    name: name,
    price: price,
    quantity: quantity ?? this.quantity,
  );
}

const cartWhatsAppTemplateFallbacks = <String, String>{
  'cart_whatsapp_header': 'طلب من مطعم أسماك الزفر:',
  'cart_whatsapp_item_count': 'عدد الأصناف: {count}',
  'cart_whatsapp_item': '{quantity}× {name}{price_suffix}',
  'cart_whatsapp_item_price': ' — {price}',
  'cart_whatsapp_item_total': 'إجمالي الصنف: {unitTotal} ج.م',
  'cart_whatsapp_totals': 'الإجمالي: {orderTotal} ج.م',
  'cart_whatsapp_requested_pickup': 'الموعد المطلوب للاستلام: {datetime}',
  'cart_whatsapp_price_note':
      'السعر تقديري، يرجى تأكيد السعر وساعات العمل قبل التجهيز.',
};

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
    if (value != null) {
      final now = DateTime.now();
      final lastDate = now.add(const Duration(days: 60));
      if (value.isBefore(now) || value.isAfter(lastDate)) return;
    }
    _requestedPickupAt = value;
    _emitCopy();
  }

  void addProduct(ProductEntity product) {
    final id = product.id.trim().isEmpty
        ? (product.name.trim().isEmpty
              ? product.title.trim()
              : product.name.trim())
        : product.id.trim();
    final name = (product.name.trim().isEmpty
        ? product.title.trim()
        : product.name.trim());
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

  num get orderTotal => state.fold<num>(0, (sum, e) => sum + e.unitTotal);
  num get grandTotal => orderTotal;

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

  String get whatsAppMessage => whatsAppMessageWithTemplates(const {});

  String whatsAppMessageWithTemplates(Map<String, String> templates) {
    String template(String key) {
      final value = templates[key];
      if (value != null && value.trim().isNotEmpty) return value;
      return cartWhatsAppTemplateFallbacks[key]!;
    }

    final lines = <String>[
      template('cart_whatsapp_header'),
      renderWhatsAppTemplate(template('cart_whatsapp_item_count'), {
        'count': '$totalItems',
      }),
      '',
    ];
    for (final item in state) {
      var priceSuffix = '';
      if (item.price.isNotEmpty) {
        final renderedPrice = renderWhatsAppTemplate(
          template('cart_whatsapp_item_price'),
          {'price': item.price},
        );
        priceSuffix = renderedPrice.isEmpty || renderedPrice.startsWith(' ')
            ? renderedPrice
            : ' $renderedPrice';
      }
      final renderedItem = renderWhatsAppTemplate(
        template('cart_whatsapp_item'),
        {
          'quantity': '${item.quantity}',
          'name': item.name,
          'price_suffix': priceSuffix,
          'unit_price': formatCartNumber(item.unitPrice ?? 0),
          'unitPrice': formatCartNumber(item.unitPrice ?? 0),
          'unit_total': formatCartNumber(item.unitTotal),
          'unitTotal': formatCartNumber(item.unitTotal),
        },
      );
      lines.add(renderedItem);
      lines.add(
        renderWhatsAppTemplate(template('cart_whatsapp_item_total'), {
          'unit_total': formatCartNumber(item.unitTotal),
          'unitTotal': formatCartNumber(item.unitTotal),
        }),
      );
    }
    lines.add(
      renderWhatsAppTemplate(template('cart_whatsapp_totals'), {
        'order_total': formatCartNumber(orderTotal),
        'orderTotal': formatCartNumber(orderTotal),
        'grand_total': formatCartNumber(grandTotal),
        'grandTotal': formatCartNumber(grandTotal),
      }),
    );
    lines.add('');
    final requestedPickupAt = _requestedPickupAt;
    if (requestedPickupAt != null) {
      lines.add(
        renderWhatsAppTemplate(template('cart_whatsapp_requested_pickup'), {
          'datetime': formatRequestedPickupAt(requestedPickupAt),
        }),
      );
    }
    lines.add(template('cart_whatsapp_price_note'));
    return lines.join('\n');
  }

  Uri get whatsAppUri => whatsAppUriWithTemplates(const {});

  Uri whatsAppUriWithTemplates(
    Map<String, String> templates, {
    String number = defaultWhatsAppNumber,
  }) {
    return Uri.https('wa.me', '/${normalizeWhatsAppNumber(number)}', {
      'text': whatsAppMessageWithTemplates(templates),
    });
  }
}

String formatCartNumber(num value) {
  if (value == value.truncate()) return value.truncate().toString();
  return value.toString();
}

String formatRequestedPickupAt(DateTime value) {
  String twoDigits(int number) {
    return number.toString().padLeft(2, '0');
  }

  return '${value.year}-${twoDigits(value.month)}-${twoDigits(value.day)} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
}
