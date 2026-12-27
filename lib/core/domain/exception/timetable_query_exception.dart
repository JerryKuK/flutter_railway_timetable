/// 向後端查班次或取車站清單失敗的原因。
enum TimetableQueryFailure {
  /// 連線、送出或接收逾時。
  timeout,

  /// 後端回報請求太頻繁（HTTP 429）。
  rateLimited,

  /// 其餘的網路失敗。
  other,
}

/// 向後端查班次或取車站清單失敗。「這天尚未提供」是另一個例外：
/// `TimetableDateUnavailableException`。
class TimetableQueryException implements Exception {
  final TimetableQueryFailure reason;

  const TimetableQueryException(this.reason);
}
