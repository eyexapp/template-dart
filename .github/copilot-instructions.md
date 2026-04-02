# Dart Shelf Backend — Copilot Instructions

## Project Overview
Dart backend service template built on **Shelf + shelf_router**.
Layered architecture with DI via **get_it**, environment config via **dotenv**,
strict linting via **very_good_analysis**.

## Architecture

```
bin/server.dart          → Entry point: load env, init DI, start HTTP server
lib/app.dart             → App configuration: wire middleware + routes
lib/config/env.dart      → Environment variables (dotenv + Platform.environment)
lib/di/injection.dart    → Dependency injection setup (get_it)
lib/middleware/           → Shelf middleware (JSON content-type)
lib/handlers/            → Route handlers (health, hello)
lib/services/            → Business logic (greeting service)
test/                    → Unit tests mirroring lib/ structure
```

## Conventions

- **Dart SDK**: ^3.5.0
- **Linting**: `very_good_analysis` — zero warnings required
- **Formatting**: `dart format` — enforced in CI
- **Naming**: snake_case for files, camelCase for variables, PascalCase for classes
- **Imports**: Use `package:myapp/...` for lib imports, sort alphabetically
- **Routing**: Mount sub-routers via `Router()..mount('/prefix', handler.router.call)`
- **DI**: Register services in `lib/di/injection.dart`, resolve via `getIt<T>()`
- **Responses**: Always return JSON — middleware auto-sets Content-Type
- **Testing**: Unit tests for services and handlers, use `shelf` test handler pattern

## Adding a New Feature

1. Create service in `lib/services/` with business logic
2. Register service in `lib/di/injection.dart`
3. Create handler in `lib/handlers/` with Router getter
4. Mount handler in `lib/app.dart`
5. Add tests in `test/` mirroring the lib structure

## Commands

```bash
dart pub get              # Install dependencies
dart analyze              # Static analysis
dart format .             # Format code
dart test                 # Run tests
dart run bin/server.dart  # Start dev server
```
