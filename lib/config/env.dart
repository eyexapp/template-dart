import 'package:dotenv/dotenv.dart';

class Env {
  Env._();

  static late final int port;
  static late final String logLevel;

  static void load() {
    final env = DotEnv(includePlatformEnvironment: true)..load();

    port = int.parse(env.getOrElse('PORT', () => '8080'));
    logLevel = env.getOrElse('LOG_LEVEL', () => 'info');
  }
}
