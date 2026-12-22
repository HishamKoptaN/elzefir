import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/extensions/theme_ext.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/widgets/navigation/custom_app_bar.dart';
import '../bloc/notifications_bloc.dart';
import 'widgets/notification_item.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});
  static const String routeName = 'notifications';
  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'الإشعارات'),
      body: Container(
        color: context.colorScheme.surface,
        child: BlocBuilder<NotificationsBloc, NotificationsState>(
          bloc: getIt<NotificationsBloc>(),
          builder: (context, state) {
            return state.maybeMap(
              loaded: (state) {
                final items = state.notifications ?? const [];
                if (items.isEmpty) {
                  return const _EmptyNotifications();
                }
                return ListView.separated(
                  padding: .symmetric(vertical: 8.h),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return NotificationItem(
                      notification: item,
                      onTap: item.read
                          ? null
                          : () {
                              getIt<NotificationsBloc>().add(
                                NotificationsEvent.markAsRead(id: item.id),
                              );
                            },
                    );
                  },
                  separatorBuilder: (context, index) {
                    return Gap(10.h);
                  },
                );
              },
              initial: (state) {
                getIt<NotificationsBloc>().add(
                  const NotificationsEvent.watch(),
                );
                return const SizedBox.shrink();
              },
              failure: (state) => const _EmptyNotifications(),
              orElse: () => const SizedBox(),
            );
          },
        ),
      ),
    );
  }
}

/// رسالة واضحة عندما لا توجد إشعارات.
class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: .min,
        children: [
          FaIcon(
            FontAwesomeIcons.bell,
            size: 42.r,
            color: colors.outline,
          ),
          Gap(12.h),
          Text('لا توجد إشعارات', style: context.textTheme.titleMedium),
          Gap(4.h),
          Text(
            'هتظهر هنا إشعارات طلباتك أول ما توصل.',
            style: context.textTheme.bodySmall?.copyWith(color: colors.outline),
            textAlign: .center,
          ),
        ],
      ),
    );
  }
}
