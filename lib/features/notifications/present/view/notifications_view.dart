import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/extensions/theme_ext.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'الإشعارات'),
      body: Container(
        color: context.colorScheme.surface,
        width: double.infinity,
        height: double.infinity,
        child: Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerLowest,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                BlocBuilder<NotificationsBloc, NotificationsState>(
                  bloc: getIt<NotificationsBloc>(),
                  builder: (context, state) {
                    return state.maybeMap(
                      loaded: (state) {
                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: state.notifications?.length ?? 0,
                          itemBuilder: (context, i) {
                            return NotificationItem(
                              notification: state.notifications![i],
                              onTap: state.notifications![i].read
                                  ? null
                                  : () {
                                      getIt<NotificationsBloc>().add(
                                        NotificationsEvent.markAsRead(
                                          id: state.notifications![i].id,
                                        ),
                                      );
                                    },
                            );
                          },
                          separatorBuilder: (context, i) {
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
                      orElse: () {
                        return const SizedBox();
                      },
                    );
                  },
                ),
                // ...sectionsToShow.entries.expand(
                //   (entry) => [
                //     _SectionLabel(text: entry.key),
                //     _NotificationsCard(items: entry.value),
                //     const SizedBox(height: 16),
                //   ],
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
