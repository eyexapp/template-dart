---
name: security-performance
type: knowledge
version: 1.0.0
agent: CodeActAgent
triggers:
  - security
  - performance
  - isolate
  - jwt
  - validation
---

# Security & Performance — Dart Backend

## Performance

### Isolates (Concurrency)

```dart
// Multi-isolate server
final server = await HttpServer.bind('0.0.0.0', 8080, shared: true);
// Run handler in separate isolate for CPU-heavy work
final result = await Isolate.run(() => heavyComputation(data));
```

- Dart is single-threaded — use `Isolate.run()` for CPU-bound work.
- `shelf_io.serve` handles async I/O efficiently on single thread.
- For high throughput: run multiple isolates sharing the same port.

### AOT Performance

- AOT-compiled server starts in milliseconds.
- Lower memory than JIT — ideal for containers.
- No warmup period — consistent latency from first request.

### Database Connection Pooling

- Use connection pools for PostgreSQL/MySQL.
- Close connections in shutdown handler.
- Set pool size based on expected concurrency.

## Security

### JWT Authentication Middleware

```dart
Middleware jwtAuth(String secret) => (Handler handler) => (Request request) {
  final auth = request.headers['Authorization'];
  if (auth == null || !auth.startsWith('Bearer ')) {
    return Response(401, body: '{"error": "Unauthorized"}');
  }
  final token = auth.substring(7);
  try {
    final payload = JWT.verify(token, SecretKey(secret));
    final updatedRequest = request.change(context: {'userId': payload.subject});
    return handler(updatedRequest);
  } on JWTError {
    return Response(401, body: '{"error": "Invalid token"}');
  }
};
```

### Input Validation

- Validate all JSON input before processing.
- Type-cast with null checks: `json['name'] as String?`.
- Reject unexpected fields — whitelist approach.
- Sanitize strings before database operations.

### CORS Middleware

```dart
Middleware corsMiddleware() => createMiddleware(
  responseHandler: (response) => response.change(headers: {
    'Access-Control-Allow-Origin': 'https://myapp.com',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  }),
);
```

### Secrets

- Environment variables for all secrets.
- `Platform.environment['DB_URL']` — no hardcoded values.
- Use `.env` file with `dotenv` package for local dev.
