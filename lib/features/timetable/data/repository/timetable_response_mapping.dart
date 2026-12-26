import 'package:dio/dio.dart';
import '../../domain/entity/train.dart';
import '../../domain/exception/timetable_date_unavailable_exception.dart';
import '../dto/timetable_response_dto.dart';

// 台鐵、高鐵與轉乘 repository 共用的後端時刻表回應轉換。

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

/// 把班次查詢的 HTTP 錯誤轉成 App 的例外：404 是這天尚未提供，429 帶頻率超限
/// 的訊息，其餘原樣拋出。
Never throwTimetableError(DioException e) {
  switch (e.response?.statusCode) {
    case 404:
      throw const TimetableDateUnavailableException();
    case 429:
      throw DioException(
        requestOptions: e.requestOptions,
        response: e.response,
        type: DioExceptionType.badResponse,
        message: 'API 請求頻率超限，請稍後再試',
      );
    default:
      throw e;
  }
}
