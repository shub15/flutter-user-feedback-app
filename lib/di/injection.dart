import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../data/repositories/feedback_repository.dart';
import '../data/repositories/owner_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/biometric_service.dart';
import '../data/services/csv_export_service.dart';
import '../data/services/database_service.dart';
import '../data/services/device_info_service.dart';
import '../data/services/media_storage_service.dart';
import '../logic/auth/auth_bloc.dart';
import '../logic/export/export_bloc.dart';
import '../logic/feedback/feedback_bloc.dart';

final GetIt getIt = GetIt.instance;

/// Configures every service and bloc in one place.
Future<void> configureDependencies() async {
  final DatabaseService databaseService = DatabaseService(
    databasePath: await _databasePath(),
  );
  await databaseService.init();

  getIt
    ..registerSingleton<DatabaseService>(databaseService)
    ..registerLazySingleton<OwnerRepository>(
      () => OwnerRepository(getIt<DatabaseService>()),
    )
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepository(getIt<DatabaseService>()),
    )
    ..registerLazySingleton<MediaStorageService>(MediaStorageService.new)
    ..registerLazySingleton<DeviceInfoService>(DeviceInfoService.new)
    ..registerLazySingleton<BiometricService>(BiometricService.new)
    ..registerLazySingleton<AuthService>(AuthService.new)
    ..registerLazySingleton<CsvExportService>(
      () => CsvExportService(
        feedbackRepository: getIt<FeedbackRepository>(),
        mediaStorage: getIt<MediaStorageService>(),
      ),
    )
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        authService: getIt<AuthService>(),
        ownerRepository: getIt<OwnerRepository>(),
      ),
    )
    ..registerFactory<FeedbackBloc>(
      () => FeedbackBloc(
        feedbackRepository: getIt<FeedbackRepository>(),
        mediaStorage: getIt<MediaStorageService>(),
        deviceInfo: getIt<DeviceInfoService>(),
      ),
    )
    ..registerFactory<ExportBloc>(
      () => ExportBloc(
        feedbackRepository: getIt<FeedbackRepository>(),
        biometricService: getIt<BiometricService>(),
        csvExportService: getIt<CsvExportService>(),
      ),
    );
}

Future<String> _databasePath() async {
  if (Platform.isAndroid || Platform.isIOS) {
    return p.join(await getDatabasesPath(), 'echo_feedback.db');
  }
  final Directory directory = await getApplicationSupportDirectory();
  return p.join(directory.path, 'echo_feedback.db');
}
