import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:myapp/handlers/hello_handler.dart';
import 'package:myapp/services/greeting_service.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late HelloHandler handler;
  late Handler pipeline;

  setUp(() {
    final getIt = GetIt.instance;
    if (!getIt.isRegistered<GreetingService>()) {
      getIt.registerLazySingleton<GreetingService>(GreetingService.new);
    }
    handler = HelloHandler();
    pipeline = handler.router.call;
  });

  group('HelloHandler', () {
    test('GET /hello/ returns default greeting', () async {
      final request = Request('GET', Uri.parse('http://localhost/'));
      final response = await pipeline(request);

      expect(response.statusCode, equals(200));
      final body = jsonDecode(await response.readAsString()) as Map;
      expect(body['message'], equals('Hello, World!'));
    });

    test('GET /hello/<name> returns personalized greeting', () async {
      final request = Request('GET', Uri.parse('http://localhost/Dart'));
      final response = await pipeline(request);

      expect(response.statusCode, equals(200));
      final body = jsonDecode(await response.readAsString()) as Map;
      expect(body['message'], equals('Hello, Dart!'));
    });
  });
}
