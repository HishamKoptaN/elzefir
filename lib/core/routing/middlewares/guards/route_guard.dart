import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

abstract interface class RouteGuard {
  String? redirect(BuildContext context, GoRouterState state);
}
