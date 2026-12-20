import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/utils/extensions/device_type_extension.dart';
import '../../../core/utils/extensions/theme_ext.dart';
import '../domain/entities/restaurant_info_entity.dart';
import 'widgets/restaurant_info_builder.dart';
import 'widgets/body_widget.dart';
import 'widgets/drawer/drawer.dart';
import 'widgets/floating_nav/floating_section_nav.dart';
import 'widgets/floating_nav/section_nav_item.dart';
import 'widgets/floating_nav/section_scroll_tracker.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  static const String routeName = "home";
  @override
  State<HomeView> createState() {
    return _HomeViewState();
  }
}

class _HomeViewState extends State<HomeView> {
  final scrollController = ScrollController();
  final heroKey = GlobalKey();
  final galleryKey = GlobalKey();
  final productsKey = GlobalKey();
  final pricesKey = GlobalKey();
  final ordersKey = GlobalKey();
  final aboutKey = GlobalKey();
  final reviewsKey = GlobalKey();
  final contactKey = GlobalKey();
  final sectionScrollInProgress = ValueNotifier(false);

  Future<void> scrollToSection(GlobalKey key) async {
    if (sectionScrollInProgress.value) return;
    sectionScrollInProgress.value = true;
    try {
      final first = sectionScrollTarget(
        key: key,
        controller: scrollController,
        topKey: heroKey,
      );
      if (first == null) return;
      await scrollController.animateTo(
        first,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      // القوائم الكسولة تُبنى تدريجيًا: القسم البعيد قد لا يكون له موضع بعد،
      // فتتقدم شاشة شاشة حتى يُبنى، ثم تقفز إلى إزاحته الدقيقة.
      for (var attempt = 0; attempt < 30; attempt++) {
        final position = scrollController.position;
        final target = sectionScrollTarget(
          key: key,
          controller: scrollController,
          topKey: heroKey,
        );
        final double next;
        if (target != null) {
          next = target.clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          );
          if ((scrollController.offset - next).abs() < 2) return;
        } else {
          // لا موضع بعد للقسم: نقفز لنهاية الصفحة فتُبنى كل الأقسام،
          // ثم نحسب موضعه الدقيق في المحاولة التالية.
          next = position.maxScrollExtent;
          if ((scrollController.offset - next).abs() < 2) return;
        }
        scrollController.jumpTo(next);
        await WidgetsBinding.instance.endOfFrame;
      }
    } finally {
      sectionScrollInProgress.value = false;
    }
  }

  List<SectionNavItem> _navItems(RestaurantInfoEntity info) {
    return [
      .new(
        label: info.text('nav_home', 'الرئيسية'),
        icon: FontAwesomeIcons.house,
        key: heroKey,
      ),
      .new(
        label: info.text('nav_gallery', 'المعرض'),
        icon: FontAwesomeIcons.images,
        key: galleryKey,
      ),
      .new(
        label: info.text('nav_products', 'القائمة'),
        icon: FontAwesomeIcons.utensils,
        key: productsKey,
      ),
      .new(
        label: info.text('nav_prices', 'الأسعار'),
        icon: FontAwesomeIcons.tag,
        key: pricesKey,
      ),
      .new(
        label: info.text('nav_orders', 'الطلبات'),
        icon: FontAwesomeIcons.bagShopping,
        key: ordersKey,
      ),
      .new(
        label: info.text('nav_reviews', 'آراء العملاء'),
        icon: FontAwesomeIcons.commentDots,
        key: reviewsKey,
      ),
      .new(
        label: info.text('nav_contact', 'تواصل'),
        icon: FontAwesomeIcons.phone,
        key: contactKey,
      ),
    ];
  }

  @override
  void dispose() {
    scrollController.dispose();
    sectionScrollInProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RestaurantInfoBuilder(
      builder: (context, info) {
        final items = _navItems(info);
        return Scaffold(
      backgroundColor: context.colorScheme.surface,
      drawer: !context.isDesk ? ElzefirDrawer() : null,
      body: Stack(
        children: [
          BodyWidget(
            controller: scrollController,
            heroKey: heroKey,
            galleryKey: galleryKey,
            productsKey: productsKey,
            pricesKey: pricesKey,
            ordersKey: ordersKey,
            reviewsKey: reviewsKey,
            contactKey: contactKey,
            sectionScrollInProgress: sectionScrollInProgress,
            onProcudcts: () {
              scrollToSection(productsKey);
            },
            onAbout: () {
              scrollToSection(productsKey);
            },
            onContact: () {
              scrollToSection(contactKey);
            },
          ),
          FloatingSectionNav(
            items: items,
            controller: scrollController,
            onSelected: (index) {
              scrollToSection(items[index].key);
            },
          ),
        ],
      ),
    );
      },
    );
  }
}
