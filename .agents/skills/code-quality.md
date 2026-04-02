---
name: code-quality
type: knowledge
version: 1.0.0
agent: CodeActAgent
triggers:
  - clean code
  - naming
  - lint
  - dart style
  - analysis
---

# Code Quality — Dart Backend

## Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| File | snake_case | `user_service.dart` |
| Class | PascalCase | `UserService` |
| Method | camelCase | `getUserById()` |
| Variable | camelCase | `activeUsers` |
| Constant | camelCase | `maxRetries` |
| Private | underscore prefix | `_validateEmail()` |
| Extension | on Type | `extension StringExt on String` |

## Data Classes

```dart
class User {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'created_at': createdAt.toIso8601String(),
  };
}
```

## Error Handling

```dart
class AppException implements Exception {
  final String message;
  final int statusCode;
  AppException(this.message, [this.statusCode = 500]);
}

class NotFoundException extends AppException {
  NotFoundException(String resource) : super('$resource not found', 404);
}

// Middleware to catch exceptions
Middleware errorHandler() => (Handler handler) => (Request request) async {
  try {
    return await handler(request);
  } on AppException catch (e) {
    return Response(e.statusCode, body: jsonEncode({'error': e.message}));
  }
};
```

## Linting — very_good_analysis

```yaml
include: package:very_good_analysis/analysis_options.yaml
```

- Strictest Dart lint rules.
- `dart analyze` — zero warnings policy.
- `dart format .` — auto-format.
