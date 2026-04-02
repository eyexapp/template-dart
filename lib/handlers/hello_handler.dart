import 'dart:convert';

import 'package:myapp/di/injection.dart';
import 'package:myapp/services/greeting_service.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class HelloHandler {
  final GreetingService _greetingService = getIt<GreetingService>();

  Router get router {
    return Router()
      ..get('/', _hello)
      ..get('/<name>', _helloName);
  }

  Response _hello(Request request) {
    final message = _greetingService.greet();
    return Response.ok(jsonEncode({'message': message}));
  }

  Response _helloName(Request request, String name) {
    final message = _greetingService.greet(name);
    return Response.ok(jsonEncode({'message': message}));
  }
}
