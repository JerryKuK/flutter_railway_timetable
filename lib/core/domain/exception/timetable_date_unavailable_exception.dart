/// 查詢的營運日後端沒有保存時刻表（後端回 404），與「當天沒有班次」不同。
class TimetableDateUnavailableException implements Exception {
  const TimetableDateUnavailableException();
}
