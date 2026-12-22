# سجل قرار معماري 0003: الاعتماد على حزمة error_handler

## القرار
تُستهلك حزمة `error_handler` من مستودع git الخاص بالمؤسسة كاعتمادية واحدة لمعالجة الأخطاء، بدل النسخة المحلية داخل `lib/core/errors`. تبقى `ApiResult` المحلية لأنها طبقة نتيجة أعمال وليست جزءًا من الحزمة.

## البدائل المرفوضة
- الإبقاء على النسخة المحلية: تكرار لنفس الكود في كل مشروع، ويخالف قاعدة الحزمة الموحدة.
- خلط النسختين: نوعان مختلفان لكل من `ErrorInfo` و`ErrorHandler` يسببان أخطاء أنواع عند الحدود بينهما.

## الأثر
- `pubspec.yaml`: اعتمادية git مثبتة على commit محدد من `HishamKoptaN/error_handler`.
- حذف `lib/core/errors/error_handler.dart` و`mappers/` و`models/error_info.dart`.
- 28 ملفًا في `lib` و15 في `test` انتقلت إلى `package:error_handler/error_handler.dart`.
- تغيرات واجهة: `ErrorHandler.handle` صار بمعاملات مسمّاة، و`ErrorInfo` بلا حقل `data`.

## التحقق
`flutter analyze` نظيف، و348 اختبارًا ناجحًا بعد الترحيل.
