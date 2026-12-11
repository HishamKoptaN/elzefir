import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:elzefir/features/home/present/widgets/site_text/site_text_cache.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'whatsapp_order_dialog.dart';
import 'whatsapp_order_options.dart';
import 'whatsapp_order_quantity.dart';

/// زر طلب المنتج عبر واتساب.
class WhatsAppOrderButton extends StatelessWidget {
  const WhatsAppOrderButton({super.key, required this.product});

  /// المنتج المطلوب طلبه.
  final ProductEntity product;

  /// رقم واتساب المطعم الافتراضي بالصيغة الدولية بدون `+`.
  static const fallbackWhatsAppNumber = '201124497981';

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          visualDensity: .compact,
          padding: .symmetric(horizontal: 14.w, vertical: 4.h),
          minimumSize: Size(0, 34.h),
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: () {
          _openWhatsAppOrder(context);
        },
        icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 14),
        label: Text(
          'الطلب عبر واتساب',
          style: context.textTheme.labelMedium,
        ),
      ),
    );
  }

  Future<void> _openWhatsAppOrder(BuildContext context) async {
    final options = quantityOptionsFor(
      product,
      SiteTextCache.cachedValue(whatsAppQuantitiesSettingKey, ''),
    );
    final quantity = await WhatsAppOrderDialog.show(
      context,
      options: options,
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
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) _showError(context);
    } catch (_) {
      if (context.mounted) _showError(context);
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
        fallbackWhatsAppNumber,
      );
      return _normalizeWhatsAppNumber(raw);
    } catch (_) {
      return fallbackWhatsAppNumber;
    }
  }

  String _normalizeWhatsAppNumber(String raw) {
    var number = raw.trim().replaceAll(RegExp(r'[^0-9+]'), '');
    if (number.startsWith('+')) number = number.substring(1);
    if (number.startsWith('00')) number = number.substring(2);
    if (number.startsWith('0') && number.length == 11) {
      number = '20${number.substring(1)}';
    }
    return number.isEmpty ? fallbackWhatsAppNumber : number;
  }

  void _showError(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح واتساب، جرّب تاني.')),
    );
  }
}
