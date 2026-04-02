import 'package:myapp/services/greeting_service.dart';
import 'package:test/test.dart';

void main() {
  late GreetingService service;

  setUp(() {
    service = GreetingService();
  });

  group('GreetingService', () {
    test('greet() returns default greeting', () {
      expect(service.greet(), equals('Hello, World!'));
    });

    test('greet(name) returns personalized greeting', () {
      expect(service.greet('Dart'), equals('Hello, Dart!'));
    });

    test('greet("") falls back to default', () {
      expect(service.greet(''), equals('Hello, World!'));
    });
  });
}
