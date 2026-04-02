---
name: architecture
type: knowledge
version: 1.0.0
agent: CodeActAgent
triggers:
  - architecture
  - shelf
  - router
  - get_it
  - dependency injection
  - middleware
---

# Architecture — Dart Backend (Shelf + shelf_router)

## Shelf HTTP Server

```dart
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

void main() async {
  final app = Router();
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsMiddleware())
      .addHandler(app.call);

  final server = await io.serve(handler, 'localhost', 8080);
  print('Server running on port ${server.port}');
}
```

## Layered Architecture

```
lib/
├── main.dart           ← Server entry, DI setup
├── config.dart         ← Environment config
├── routes/             ← shelf_router route groups
│   ├── user_routes.dart
│   └── auth_routes.dart
├── services/           ← Business logic
│   ├── user_service.dart
│   └── auth_service.dart
├── repositories/       ← Data access
│   ├── user_repository.dart
│   └── base_repository.dart
├── models/             ← Data classes
│   └── user.dart
├── middleware/          ← Shelf middleware
│   ├── auth_middleware.dart
│   └── cors_middleware.dart
└── utils/              ← Helpers
```

## Route Groups

```dart
class UserRoutes {
  final UserService _service;
  UserRoutes(this._service);

  Router get router {
    final router = Router();
    router.get('/', _getAll);
    router.get('/<id>', _getById);
    router.post('/', _create);
    router.put('/<id>', _update);
    router.delete('/<id>', _delete);
    return router;
  }

  Future<Response> _getAll(Request request) async {
    final users = await _service.getAll();
    return Response.ok(jsonEncode(users), headers: {'Content-Type': 'application/json'});
  }
}
```

## Dependency Injection — get_it

```dart
final getIt = GetIt.instance;

void setupDependencies() {
  getIt.registerSingleton<Database>(PostgresDatabase(Config.dbUrl));
  getIt.registerFactory<UserRepository>(() => UserRepository(getIt<Database>()));
  getIt.registerFactory<UserService>(() => UserService(getIt<UserRepository>()));
}
```

## Rules

- Shelf as HTTP server — lightweight, composable middleware.
- Routes → Services → Repositories — clean layered flow.
- get_it for DI — register in `main.dart`.
- All response encoding/decoding through model methods.
