import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/extensions/device_type_extension.dart';
import '../../domain/entities/restaurant_info_entity.dart';
import '../../../predictions/present/widgets/predict_and_win_section.dart';
import '../../../products/present/blocs/bloc/products_bloc.dart';
import 'footer/footer_widget.dart';
import 'gallery/gallery_section.dart';
import 'home_app_bar/home_app_bar.dart';
import 'home_app_bar/home_status_badge.dart';
import 'landing/landing_hero_section.dart';
import 'landing/landing_marquee_section.dart';
import 'menu_prices_section.dart';
import 'orders/orders_teaser_section.dart';
import 'products/products_auto_loader.dart';
import 'products/products_list_section.dart';
import 'products/settlement_section.dart';
import 'reviews/reviews_section.dart';
import 'products/products_section_header.dart';
import 'quick_contact/quick_contact_buttons.dart';
import 'restaurant_info_builder.dart';

class BodyWidget extends StatefulWidget {
  const BodyWidget({
    super.key,
    required this.controller,
    required this.heroKey,
    required this.galleryKey,
    required this.productsKey,
    required this.pricesKey,
    required this.ordersKey,
    required this.reviewsKey,
    required this.contactKey,
    required this.onProcudcts,
    required this.onAbout,
    required this.onContact,
    this.sectionScrollInProgress,
  });

  final ScrollController controller;
  final GlobalKey heroKey;
  final GlobalKey galleryKey;
  final GlobalKey productsKey;
  final GlobalKey pricesKey;
  final GlobalKey ordersKey;
  final GlobalKey reviewsKey;
  final GlobalKey contactKey;
  final VoidCallback onProcudcts;
  final VoidCallback onAbout;
  final VoidCallback onContact;

  /// يشير إلى أن انتقالًا برمجيًا بين الأقسام جارٍ الآن.
  final ValueListenable<bool>? sectionScrollInProgress;

  @override
  State<BodyWidget> createState() => _BodyWidgetState();
}

class _BodyWidgetState extends State<BodyWidget> {
  @override
  void initState() {
    super.initState();
    getIt<ProductsBloc>().add(const .getPage());
  }

  @override
  Widget build(BuildContext context) {
    return RestaurantInfoBuilder(
      builder: (context, info) {
        return ProductsAutoLoader(
          suspended: widget.sectionScrollInProgress,
          child: CustomScrollView(
            controller: widget.controller,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: .only(
                  left: 12.w,
                  right: 12.w,
                  bottom: context.isMob ? 88.h : 0,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: .center,
                        children: [
                          HomeAppBar(
                            onMenu: widget.onProcudcts,
                            onAbout: widget.onAbout,
                            onContact: widget.onContact,
                          ),
                          SizedBox(height: 12.h),
                          const HomeStatusBadge(),
                          SizedBox(height: 12.h),
                        ],
                      ),
                    ),
                    ..._slivers(info),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// الأقسام السبعة القابلة لإعادة الترتيب من الداشبورد كأجزاء sliver.
  /// أي معرّف غير معروف يُتجاهل، وما لم يُذكر يبقى في نهاية الصفحة.
  List<Widget> _slivers(RestaurantInfoEntity info) {
    final blocks = <String, Widget>{
      'hero': _box(
        Column(
          spacing: 12.h,
          children: [
            LandingHeroSection(
              key: widget.heroKey,
              onExplore: widget.onProcudcts,
            ),
            const LandingMarqueeSection(),
          ],
        ),
      ),
      'gallery': _box(
        Column(
          spacing: 12.h,
          children: [
            GallerySection(key: widget.galleryKey),
            const QuickContactButtons(),
          ],
        ),
      ),
      'products': SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: .only(bottom: 12.h),
              child: KeyedSubtree(
                key: widget.productsKey,
                child: const ProductsSectionHeader(),
              ),
            ),
          ),
          const ProductsSliver(),
        ],
      ),
      'prices': _box(
        Column(
          key: widget.pricesKey,
          spacing: 12.h,
          children: [
            const MenuPricesSection(),
            const SettlementSection(),
          ],
        ),
      ),
      'orders': _box(
        KeyedSubtree(
          key: widget.ordersKey,
          child: const OrdersTeaserSection(),
        ),
      ),
      // 'about' section hidden on home landing per product request.
      'reviews': _box(
        KeyedSubtree(
          key: widget.reviewsKey,
          child: ReviewsSection(info: info),
        ),
      ),
      'predictions': _box(const PredictAndWinSection()),
      'contact': _box(
        FooterWidget(key: widget.contactKey, onAbout: widget.onAbout),
      ),
    };

    final ordered = <Widget>[];
    final raw = info.raw['section_order_json'];
    if (raw is String && raw.trim().isNotEmpty) {
      for (final id in raw.split(RegExp(r'[,\n]'))) {
        final block = blocks.remove(id.trim());
        if (block != null) ordered.add(block);
      }
    }
    ordered.addAll(blocks.values);
    return ordered;
  }

  /// يغلّف قسمًا عاديًا كجزء sliver مع مسافة أسفلية بين الأقسام.
  Widget _box(Widget child) {
    return SliverToBoxAdapter(
      child: Padding(padding: .only(bottom: 12.h), child: child),
    );
  }
}
