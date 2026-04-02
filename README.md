# Dart Shelf Backend Template

A production-ready Dart backend template built on **Shelf + shelf_router** with layered architecture, dependency injection, and Docker support.

## Features

- **Shelf + shelf_router** — lightweight HTTP server with declarative routing
- **get_it** — service locator for clean dependency injection
- **dotenv** — environment configuration from `.env` files
- **very_good_analysis** — strict Dart linting
- **Docker** — multi-stage AOT build to scratch (minimal image)
- **GitHub Actions CI** — analyze, format, test, Docker build

## Quick Start

```bash
# Install dependencies
dart pub get

# Copy environment config
cp .env.example .env

# Start the server
dart run bin/server.dart
```

The server starts on `http://localhost:8080`.

## API Endpoints

| Method | Path | Response |
|--------|------|----------|
| GET | `/health/` | `{"status": "ok"}` |
| GET | `/hello/` | `{"message": "Hello, World!"}` |
| GET | `/hello/<name>` | `{"message": "Hello, <name>!"}` |

## Project Structure

```
bin/server.dart              → Entry point
lib/
├── app.dart                 → App configuration (routes + middleware)
├── config/env.dart          → Environment variables
├── di/injection.dart        → Dependency injection setup
├── middleware/               → Shelf middleware
├── handlers/                → Route handlers
└── services/                → Business logic
test/                        → Unit tests
```

## Development

```bash
dart analyze              # Static analysis
dart format .             # Format code
dart test                 # Run tests
```

## Docker

```bash
# Build
docker build -t myapp .

# Run
docker run -p 8080:8080 myapp

# Or with docker-compose
docker compose up
```

## Adding a Feature

1. Create a service in `lib/services/`
2. Register it in `lib/di/injection.dart`
3. Create a handler in `lib/handlers/`
4. Mount the handler in `lib/app.dart`
5. Add tests in `test/`

## License

Apache-2.0
