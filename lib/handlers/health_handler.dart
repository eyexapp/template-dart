import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class HealthHandler {
  Router get router {
    return Router()..get('/', _health);
  }

  Response _health(Request request) {
    return Response.ok(
      jsonEncode({'status': 'ok'}),
    );
  }
}
