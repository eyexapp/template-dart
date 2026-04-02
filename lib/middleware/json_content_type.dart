import 'package:shelf/shelf.dart';

Middleware jsonContentType() {
  return createMiddleware(
    responseHandler: (response) {
      if (response.headers['content-type'] == null) {
        return response.change(
          headers: {'content-type': 'application/json'},
        );
      }
      return response;
    },
  );
}
