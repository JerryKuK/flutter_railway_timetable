import 'package:injectable/injectable.dart';
import '../entity/train_page.dart';
import '../repository/timetable_repository.dart';

@injectable
class GetDailyTimetableUseCase {
  final TimetableRepository _repository;

  GetDailyTimetableUseCase(this._repository);

  Future<TrainPage> call({
    required String origin,
    required String destination,
    required String date,
    required String? after,
    required int page,
  }) {
    return _repository.getDailyTimetable(
      origin: origin,
      destination: destination,
      date: date,
      after: after,
      page: page,
    );
  }
}
