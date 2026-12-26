// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_railway_timetable/core/config/api_config.dart' as _i916;
import 'package:flutter_railway_timetable/core/database/app_database.dart'
    as _i974;
import 'package:flutter_railway_timetable/core/di/app_module.dart' as _i580;
import 'package:flutter_railway_timetable/features/home/data/repository/drift_recent_search_repository.dart'
    as _i117;
import 'package:flutter_railway_timetable/features/home/domain/repository/recent_search_repository.dart'
    as _i433;
import 'package:flutter_railway_timetable/features/timetable/data/datasource/thsr_api_service.dart'
    as _i353;
import 'package:flutter_railway_timetable/features/timetable/data/datasource/tra_api_service.dart'
    as _i525;
import 'package:flutter_railway_timetable/features/timetable/data/repository/thsr_timetable_repository_impl.dart'
    as _i778;
import 'package:flutter_railway_timetable/features/timetable/data/repository/timetable_repository_impl.dart'
    as _i692;
import 'package:flutter_railway_timetable/features/timetable/domain/repository/thsr_timetable_repository.dart'
    as _i1003;
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart'
    as _i275;
import 'package:flutter_railway_timetable/features/timetable/domain/usecase/get_daily_timetable_use_case.dart'
    as _i520;
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_bloc.dart'
    as _i6;
import 'package:flutter_railway_timetable/features/transfer/data/datasource/transfer_api_service.dart'
    as _i595;
import 'package:flutter_railway_timetable/features/transfer/data/repository/drift_transfer_memory_repository.dart'
    as _i403;
import 'package:flutter_railway_timetable/features/transfer/data/repository/transfer_repository_impl.dart'
    as _i855;
import 'package:flutter_railway_timetable/features/transfer/domain/repository/transfer_memory_repository.dart'
    as _i83;
import 'package:flutter_railway_timetable/features/transfer/domain/repository/transfer_repository.dart'
    as _i1066;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.singleton<_i916.ApiConfig>(() => appModule.apiConfig);
    gh.lazySingleton<_i974.AppDatabase>(() => appModule.appDatabase);
    gh.lazySingleton<_i83.TransferMemoryRepository>(
      () => _i403.DriftTransferMemoryRepository(gh<_i974.AppDatabase>()),
    );
    gh.lazySingleton<_i433.RecentSearchRepository>(
      () => _i117.DriftRecentSearchRepository(gh<_i974.AppDatabase>()),
    );
    gh.lazySingleton<_i361.Dio>(() => appModule.dio(gh<_i916.ApiConfig>()));
    gh.lazySingleton<_i525.TraApiService>(
      () => appModule.traApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i353.ThsrApiService>(
      () => appModule.thsrApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i595.TransferApiService>(
      () => appModule.transferApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1003.ThsrTimetableRepository>(
      () => _i778.ThsrTimetableRepositoryImpl(gh<_i353.ThsrApiService>()),
    );
    gh.lazySingleton<_i1066.TransferRepository>(
      () => _i855.TransferRepositoryImpl(gh<_i595.TransferApiService>()),
    );
    gh.lazySingleton<_i275.TimetableRepository>(
      () => _i692.TimetableRepositoryImpl(gh<_i525.TraApiService>()),
    );
    gh.factory<_i520.GetDailyTimetableUseCase>(
      () => _i520.GetDailyTimetableUseCase(gh<_i275.TimetableRepository>()),
    );
    gh.factory<_i6.TimetableBloc>(
      () => _i6.TimetableBloc(gh<_i520.GetDailyTimetableUseCase>()),
    );
    return this;
  }
}

class _$AppModule extends _i580.AppModule {}
