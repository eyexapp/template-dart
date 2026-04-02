---
name: version-control
type: knowledge
version: 1.0.0
agent: CodeActAgent
triggers:
  - git
  - commit
  - ci
  - build
  - deploy
---

# Version Control — Dart Backend

## Commits (Conventional)

- `feat(users): add pagination to user list`
- `fix(auth): validate JWT expiry claim`
- `refactor(routes): extract middleware pipeline`

## CI Pipeline

1. `dart pub get`
2. `dart analyze` — lint
3. `dart format --set-exit-if-changed .` — format check
4. `dart test --coverage` — tests
5. `dart compile exe bin/server.dart -o server` — AOT compile

## Build — AOT Compilation

```bash
dart compile exe lib/main.dart -o build/server
```

- Single binary — no Dart runtime needed on server.
- Fast startup, small memory footprint.
- Ideal for Docker deployment.

## .gitignore

```
.dart_tool/
build/
pubspec.lock  # commit for apps
.env
coverage/
```

## Docker

```dockerfile
FROM dart:stable AS build
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get
COPY . .
RUN dart compile exe lib/main.dart -o build/server

FROM gcr.io/distroless/base-debian12
COPY --from=build /app/build/server /server
EXPOSE 8080
CMD ["/server"]
```
