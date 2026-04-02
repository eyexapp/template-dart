import 'package:get_it/get_it.dart';

import 'package:myapp/services/greeting_service.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton<GreetingService>(GreetingService.new);
}
