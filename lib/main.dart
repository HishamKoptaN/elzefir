import 'core/analytics/consent_service.dart';
import 'core/update/present/bloc/update_bloc.dart';
import 'elzefir.dart';
import 'config/env_config.dart';

import 'dart:async';
import 'dart:js_interop';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import 'core/widgets/custom_error_widget.dart';
import 'core/di/dependency_injection.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

@JS('removeSplashFromWeb')
external void _removeSplashFromWeb();

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    // لا نفرض شجرة semantics على كل زوار الويب: فتحها لكل أحد يكلّف
    // رسمًا مستمرًا، والمتصفح يفعّلها تلقائيًا عند احتياج قارئ الشاشة.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: EnvConfig.config.firebaseOptions);
    }
    // await FirebaseMessagingService.initialize();
    if (!kIsWeb && kReleaseMode) {
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
    configureDependencies();
    intl.Intl.defaultLocale = 'ar';
    usePathUrlStrategy();
    if (kDebugMode) {
      // await SharedPrefHelper.setSecuredString(
      //   key: SharedPrefKeys.jwtToken,
      //   value: '720|oZpdN9poVxzMRxXUdJU85YYpTYbmQSpjSBX4Vgdgb3de16c1',
      // );
      // await SharedPrefHelper.clearAllData();
      // await SharedPrefHelper.clearAllSecuredData();
    }
    runApp(const Elzefir());
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _removeSplashFromWeb();
        } catch (_) {
          // الدالة قد تكون غائبة في بناءات قديمة؛ تجاهل بأمان.
        }
      });
    }
    // لا تُؤجّر الواجهة على إعدادات التحليلات؛ تُطبَّق في الخلفية.
    unawaited(getIt<ConsentService>().applyStoredConsent());
    final updateCompleter = Completer();
    getIt<UpdateBloc>().add(.check(onComplete: updateCompleter));
  } catch (e, st) {
    debugPrint('🔥 Firebase init error: $e');
    debugPrint('$st');
    _handleError(error: e, stackTrace: st, context: 'app initialization');
  }
}

void _handleError({
  required Object error,
  required StackTrace stackTrace,
  required String context,
}) {
  debugPrint('🔥 Error ($context): $error');
  debugPrint('$stackTrace');
  runApp(
    CustomErrorWidget(
      errorDetails: FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'app',
        context: ErrorDescription(context),
      ),
    ),
  );
}
