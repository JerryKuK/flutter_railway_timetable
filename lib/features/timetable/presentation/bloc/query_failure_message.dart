import '../../../../core/domain/exception/timetable_query_exception.dart';

const _otherFailure = '連線失敗，請稍後再試';

/// 向後端取資料失敗時給旅客看的字樣；查班次與載入車站清單共用。
/// 不是「查詢失敗」的例外一律當成其他失敗。
String queryFailureMessage(Object error) {
  if (error is! TimetableQueryException) return _otherFailure;
  return switch (error.reason) {
    TimetableQueryFailure.timeout => '連線逾時，請檢查網路後重試',
    TimetableQueryFailure.rateLimited => 'API 請求頻率超限，請稍後再試',
    TimetableQueryFailure.other => _otherFailure,
  };
}
