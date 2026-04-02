# AGENTS.md — Dart Shelf Backend Service

## Project Identity

| Key | Value |
|-----|-------|
| Language | Dart 3.5+ (null-safe, strict) |
| Category | Backend API |
| Framework | Shelf + shelf_router |
| DI | get_it |
| Config | dotenv + Platform.environment |
| Linting | very_good_analysis (zero warnings) |
| Testing | dart test |

---

## Architecture — Layered with DI

```
bin/
└── server.dart          ← Entry point: load env, init DI, start HTTP server
lib/
├── app.dart             ← Wire middleware pipeline + mount routes
├── config/
│   └── env.dart         ← Environment variables (dotenv + Platform.environment)
├── di/
│   └── injection.dart   ← get_it service registration
├── middleware/           ← Shelf middleware (JSON, CORS, auth, logging)
├── handlers/            ← Route handlers (one per domain)
├── services/            ← Business logic layer
├── repositories/        ← Data access layer (DB, external APIs)
├── models/              ← Data classes, DTOs
└── utils/               ← Pure utility functions
test/                    ← Mirror lib/ structure
```

### Dependency Flow
```
bin/server.dart → lib/app.dart → handlers/ → services/ → repositories/
                                                       ↗ models/
```

### Strict Layer Rules

| Layer | Can Import From | NEVER Imports |
|-------|----------------|---------------|
| `handlers/` | services/, models/, middleware/ | repositories/ directly |
| `services/` | repositories/, models/, config/ | handlers/, middleware/ |
| `repositories/` | models/, config/ | services/, handlers/ |
| `middleware/` | config/, models/ | handlers/, services/ |
| `models/` | Nothing | Everything else |
| `config/` | Nothing | Everything else |

---

## Adding New Code — Where Things Go

### New Feature Endpoint
1. Create service in `lib/services/<name>_service.dart` with business logic
2. Register service in `lib/di/injection.dart`
3. Create handler in `lib/handlers/<name>_handler.dart` with Router getter
4. Mount handler in `lib/app.dart`: `..mount('/prefix', handler.router.call)`
5. Add tests in `test/` mirroring lib structure

### New Model
```dart
// lib/models/user.dart
class User {
  final String id;
  final String name;
  final String email;

  const User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};
}
```

### New Middleware
1. Create in `lib/middleware/<name>_middleware.dart`
2. Return `Middleware` (Shelf typedef)
3. Add to pipeline in `lib/app.dart`

### New Service
1. Create in `lib/services/<name>_service.dart`
2. Accept dependencies via constructor
3. Register in `lib/di/injection.dart`: `getIt.registerLazySingleton(() => ...)`

---

## Design & Architecture Principles

### SOLID in Dart Shelf Context
- **S**: Handlers parse requests + return responses. Services contain business logic. Repositories handle data.
- **O**: Add new handlers by mounting — never modify existing handlers for new features.
- **L**: All service implementations must fulfill their interface contracts.
- **I**: Small, focused service interfaces. `UserService` doesn't handle auth.
- **D**: All dependencies injected via get_it — never instantiate inside handlers/services.

### Dependency Injection — Mandatory
```dart
// ✅ CORRECT — resolve via get_it
final userService = getIt<UserService>();

// lib/di/injection.dart
void configureDependencies() {
  getIt.registerLazySingleton<UserRepository>(() => UserRepositoryImpl());
  getIt.registerLazySingleton<UserService>(
    () => UserService(getIt<UserRepository>()),
  );
}

// ❌ WRONG — manual construction
final service = UserService(UserRepositoryImpl());
```

### Handler Pattern
```dart
class UserHandler {
  final UserService _userService;

  UserHandler(this._userService);

  Router get router {
    final router = Router();

    router.get('/', _getAll);
    router.get('/<id>', _getById);
    router.post('/', _create);

    return router;
  }

  Future<Response> _getAll(Request request) async {
    final users = await _userService.getAll();
    return Response.ok(jsonEncode(users.map((u) => u.toJson()).toList()));
  }
  // ...
}
```

### YAGNI
- Don't create abstract classes until you have 2+ implementations
- Don't add middleware until a cross-cutting concern is proven
- Start with simple functions, extract to classes when complexity warrants

---

## Error Handling

### Fail-Fast in Services
```dart
// ✅ Validate inputs immediately
Future<User> getById(String id) async {
  if (id.isEmpty) throw ArgumentError('User ID cannot be empty');
  final user = await _repository.findById(id);
  if (user == null) throw NotFoundException('User not found: $id');
  return user;
}
```

### Centralized Error Middleware
```dart
// ✅ Error-handling middleware catches all exceptions
Middleware errorHandler() {
  return (Handler handler) {
    return (Request request) async {
      try {
        return await handler(request);
      } on ArgumentError catch (e) {
        return Response(400, body: jsonEncode({'error': e.message}));
      } on NotFoundException catch (e) {
        return Response(404, body: jsonEncode({'error': e.message}));
      } catch (e, stack) {
        // Log error + stack trace
        return Response.internalServerError(
          body: jsonEncode({'error': 'Internal server error'}),
        );
      }
    };
  };
}
```

### Custom Exception Hierarchy
- `AppException` → base class
- `NotFoundException` → 404
- `ValidationException` → 400
- `UnauthorizedException` → 401
- Map to HTTP status codes in error middleware

---

## Code Quality

### Naming Conventions
| Artifact | Convention | Example |
|----------|-----------|---------|
| Files | snake_case | `user_service.dart` |
| Classes | PascalCase | `UserService` |
| Variables | camelCase | `userCount` |
| Constants | camelCase | `defaultPort` |
| Private members | underscore prefix | `_repository` |
| Test files | snake_case `_test` suffix | `user_service_test.dart` |

### Import Organization
```dart
// 1. Dart SDK
import 'dart:convert';
import 'dart:io';

// 2. Package imports (alphabetical)
import 'package:get_it/get_it.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

// 3. Project imports (alphabetical)
import 'package:myapp/models/user.dart';
import 'package:myapp/services/user_service.dart';
```

### Self-Documenting Code
- Handler method names describe the action: `_getAll`, `_createUser`
- Service methods read like business operations: `findActiveUsers()`, `deactivateAccount()`
- Avoid abbreviations: `userRepository`, not `userRepo`

### Comment Strategy
- `///` doc comments on all public API surfaces (services, handlers, models)
- Don't comment obvious Dart code
- Do comment non-obvious middleware ordering or DI registration order

---

## Testing Strategy

### Test Pyramid
| Level | What | Where | Tool |
|-------|------|-------|------|
| Unit | Services, repositories, utils, models | `test/` mirroring `lib/` | `dart test` |
| Integration | Handler → service → mock repo | `test/handlers/` | `dart test` + Shelf test handler |
| E2E | Full HTTP request/response | `test/e2e/` | `dart test` + `HttpServer` |

### Shelf Handler Testing Pattern
```dart
// ✅ Test handlers with Shelf's built-in test support
test('GET /users returns 200', () async {
  final handler = UserHandler(mockUserService).router.call;
  final response = await handler(Request('GET', Uri.parse('/users')));
  expect(response.statusCode, equals(200));
});
```

### What MUST Be Tested
- All service methods (mock repositories)
- All handler routes (mock services)
- All middleware (test in isolation)
- Model serialization (fromJson/toJson round-trip)
- Error cases (invalid input, not found, server errors)

---

## Security & Performance

### Input Validation
- Validate all request body fields in handlers before calling services
- Use typed model constructors — reject malformed JSON early
- Sanitize string inputs (trim whitespace, check length bounds)

### Security Headers
- Add via middleware: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`
- CORS middleware configured for allowed origins only
- Never expose stack traces in production error responses

### Performance
- Use `dart compile exe bin/server.dart` for production (AOT compilation)
- Connection pooling for database connections in repositories
- Don't create new service instances per request — get_it singletons
- Use `Future.wait()` for independent async operations
- Stream large responses instead of buffering

### Environment Security
- Load secrets from environment variables, not `.env` in production
- `.env` file for development only — gitignored
- Validate required env vars at startup (fail-fast on missing config)

---

## Commands

| Action | Command |
|--------|---------|
| Install deps | `dart pub get` |
| Run server | `dart run bin/server.dart` |
| Test | `dart test` |
| Lint | `dart analyze` |
| Format | `dart format .` |
| Build AOT | `dart compile exe bin/server.dart` |

---

## Prohibitions — NEVER Do These

1. **NEVER** suppress `very_good_analysis` warnings without documented reason
2. **NEVER** use `dynamic` type — strict typing always
3. **NEVER** instantiate services directly — use `getIt<T>()`
4. **NEVER** put business logic in handlers — handlers are thin HTTP adapters
5. **NEVER** expose stack traces in error responses — generic messages in production
6. **NEVER** hardcode configuration — use environment variables
7. **NEVER** skip null checks — Dart is null-safe for a reason
8. **NEVER** import `dart:mirrors` — it breaks AOT compilation
9. **NEVER** use mutable global state — DI singletons via get_it instead
10. **NEVER** commit `.env` file — it's gitignored for security
