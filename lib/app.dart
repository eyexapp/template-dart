import 'package:myapp/handlers/health_handler.dart';
import 'package:myapp/handlers/hello_handler.dart';
import 'package:myapp/middleware/json_content_type.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

Handler configureApp() {
  final healthHandler = HealthHandler();
  final helloHandler = HelloHandler();

  final router = Router()
    ..mount('/health', healthHandler.router.call)
    ..mount('/hello', helloHandler.router.call);

  final pipeline = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(jsonContentType())
      .addHandler(router.call);

  return pipeline;
}
