import 'package:elzefir/core/utils/whatsapp_number.dart';
import 'package:elzefir/core/widgets/buttons/primary_cta_button.dart';
import 'package:elzefir/features/home/present/widgets/site_text/site_text_cache.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../whatsapp_order/quantity/fish_count_options.dart';
import '../whatsapp_order/whatsapp_order_dialog.dart';
import '../whatsapp_order/whatsapp_order_options.dart';
import '../whatsapp_order/whatsapp_order_quantity.dart';
import 'order_now_call.dart';
import 'order_now_choice_dialog.dart';

/// زر «اطلب الآن» على كارت المنتج: اتصال بالمطعم أو طلب عبر واتساب.
class OrderNowButton extends StatefulWidget {
  const OrderNowButton({super.key, required this.product});

  /// المنتج المطلوب طلبه.
  final ProductEntity product;

  @override
  State<OrderNowButton> createState() {
    return _OrderNowButtonState();
  }
}

class _OrderNowButtonState extends State<OrderNowButton> {
  /// يمنع فتح أكثر من نافذة طلب واحدة عند الضغط المتكرر السريع.
  bool _opening = false;

  ProductEntity get product {
    return widget.product;
  }

  @override
  Widget build(BuildContext context) {
    return PrimaryCtaButton(
      label: 'اطلب الآن',
      icon: const FaIcon(FontAwesomeIcons.basketShopping),
      onPressed: () {
        _openOrderNow(context);
      },
    );
  }

  Future<void> _openOrderNow(BuildContext context) async {
    if (_opening) return;
    _opening = true;
    try {
      await _chooseAndOrder(context);
    } finally {
      _opening = false;
    }
  }

  Future<void> _chooseAndOrder(BuildContext context) async {
    final choice = await OrderNowChoiceDialog.show(
      context,
      phoneLabel: SiteTextCache.cachedValue(
        'phone_label',
        defaultOrderPhoneLabel,
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == OrderNowChoice.call) {
      await _openCall(context);
      return;
    }
    await _openWhatsAppOrder(context);
  }

  Future<void> _openCall(BuildContext context) async {
    await launchOrderNowCallWithFeedback(context);
  }

  Future<void> _openWhatsAppOrder(BuildContext context) async {
    final options = quantityOptionsFor(
      product,
      SiteTextCache.cachedValue(whatsAppQuantitiesSettingKey, ''),
    );
    final quantity = await WhatsAppOrderDialog.show(
      context,
      options: options,
      fishDefaultWeightKg: isWeightUnit(product.priceUnitLabel)
          ? fishAverageWeightFrom(
              SiteTextCache.cachedValue(fishAverageWeightSettingKey, ''),
            )
          : null,
    );
    if (quantity == null || !context.mounted) return;

    final message = buildWhatsAppOrderMessage(
      productName: _productName,
      quantityLabel: quantity.label,
      template: SiteTextCache.cachedValue(
        productOrderWhatsAppMessageKey,
        productOrderWhatsAppMessageTemplate,
      ),
    );

    try {
      final number = _whatsAppNumber();
      final uri = Uri.https('wa.me', '/$number', {'text': message});
      final launched = await launchUrl(uri, mode: .externalApplication);
      if (!launched && context.mounted) {
        _showError(context, 'تعذر فتح واتساب، جرّب تاني.');
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context, 'تعذر فتح واتساب، جرّب تاني.');
      }
    }
  }

  String get _productName {
    if (product.name.trim().isNotEmpty) return product.name.trim();
    return product.title.trim();
  }

  String _whatsAppNumber() {
    try {
      final raw = SiteTextCache.cachedValue(
        'whatsapp_number',
        defaultWhatsAppNumber,
      );
      return normalizeWhatsAppNumber(raw);
    } catch (_) {
      return defaultWhatsAppNumber;
    }
  }

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
