---
name: testing
type: knowledge
version: 1.0.0
agent: CodeActAgent
triggers:
  - test
  - dart test
  - mock
  - mocktail
  - http test
---

# Testing — Dart (dart test + mocktail)

## Service Testing

```dart
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late UserService service;
  late MockUserRepository mockRepo;

  setUp(() {
    mockRepo = MockUserRepository();
    service = UserService(mockRepo);
  });

  test('getAll returns sorted users', () async {
    when(() => mockRepo.findAll()).thenAnswer((_) async => [mockUser]);
    final result = await service.getAll();
    expect(result, hasLength(1));
    verify(() => mockRepo.findAll()).called(1);
  });
}
```

## HTTP Testing (Shelf)

```dart
import 'package:shelf/shelf.dart';
import 'dart:convert';

test('GET /users returns 200', () async {
  final routes = UserRoutes(mockService);
  final request = Request('GET', Uri.parse('http://localhost/'));
  final response = await routes.router.call(request);

  expect(response.statusCode, 200);
  final body = jsonDecode(await response.readAsString()) as List;
  expect(body, hasLength(3));
});

test('POST /users validates input', () async {
  final request = Request('POST', Uri.parse('http://localhost/'),
    body: jsonEncode({'name': ''}),
    headers: {'Content-Type': 'application/json'},
  );
  final response = await routes.router.call(request);
  expect(response.statusCode, 400);
});
```

## Mocking — mocktail

```dart
class MockDatabase extends Mock implements Database {}
class MockAuthService extends Mock implements AuthService {}
```

- No code generation required — unlike `mockito`.
- `when`, `verify`, `thenAnswer`, `thenThrow`.

## Rules

- `dart test` — runs all tests.
- Test services with mocked repositories.
- Test routes by calling handlers directly with mock Request.
- Group tests with `group()`, setup with `setUp()`.
