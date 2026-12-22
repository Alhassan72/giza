import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../utils/json_response.dart';

Router healthRoutes() {
  return Router()
    ..get('/api/health', (Request request) {
      return jsonOk({'status': 'ok', 'service': 'GIZA AuditFlow Server'});
    });
}
