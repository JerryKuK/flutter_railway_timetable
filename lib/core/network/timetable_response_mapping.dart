import 'package:dio/dio.dart';
import '../../features/timetable/domain/entity/train.dart';
import '../../features/timetable/domain/exception/timetable_date_unavailable_exception.dart';
import '../../features/timetable/domain/exception/timetable_query_exception.dart';
import 'timetable_response_dto.dart';

// 時刻表與轉乘 repository 共用的後端時刻表回應轉換。

const _taipeiOffset = Duration(hours: 8);

/// 以台北時區顯示的 `HH:mm`。
String taipeiClock(DateTime time) {
  final t = time.toUtc().add(_taipeiOffset);
  return '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';
}

/// 兩個完整日期時間相減的行車時間，例如「3 時 42 分」或「30 分」。
String travelTime(DateTime departure, DateTime arrival) {
  final minutes = arrival.difference(departure).inMinutes;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return h > 0 ? '$h 時 ${m.toString().padLeft(2, '0')} 分' : '$m 分';
}

Train traTrain(TraTrainDto t) => Train(
      trainNo: t.trainNo,
      trainTypeName: t.trainTypeNameZh,
      departureTime: taipeiClock(t.departureTime),
      arrivalTime: taipeiClock(t.arrivalTime),
      travelTime: travelTime(t.departureTime, t.arrivalTime),
      fare: t.fares?.adult,
    );

Train thsrTrain(ThsrTrainDto t) => Train(
      trainNo: t.trainNo,
      // 後端的高鐵班次沒有車種名稱
      trainTypeName: '高鐵',
      departureTime: taipeiClock(t.departureTime),
      arrivalTime: taipeiClock(t.arrivalTime),
      travelTime: travelTime(t.departureTime, t.arrivalTime),
      fare: t.fares?.unreserved,
    );

/// 把班次查詢的網路失敗換成 App 的例外：404 是這天尚未提供，其餘是帶著原因
/// （逾時、頻率超限、其他）的查詢失敗。
Never throwTimetableError(DioException e) {
  if (e.response?.statusCode == 404) {
    throw const TimetableDateUnavailableException();
  }
  throw queryExceptionFrom(e);
}

/// 網路失敗換成帶著原因（逾時、頻率超限、其他）的查詢失敗。
TimetableQueryException queryExceptionFrom(DioException e) {
  if (e.response?.statusCode == 429) {
    return const TimetableQueryException(TimetableQueryFailure.rateLimited);
  }
  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      const TimetableQueryException(TimetableQueryFailure.timeout),
    _ => const TimetableQueryException(TimetableQueryFailure.other),
  };
}
