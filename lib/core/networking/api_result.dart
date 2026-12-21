import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:error_handler/error_handler.dart';
part 'api_result.freezed.dart';

@Freezed()
abstract class ApiResult<T> with _$ApiResult<T> {
  const factory ApiResult.success({required T? data}) = Success<T>;
  const factory ApiResult.failure({required ErrorInfo errorInfo}) = Failure<T>;
}
