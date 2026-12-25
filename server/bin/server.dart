import 'dart:io';

import 'package:giza_server/db/server_database.dart';
import 'package:giza_server/routes/audit_routes.dart';
import 'package:giza_server/routes/car_routes.dart';
import 'package:giza_server/routes/config_routes.dart';
import 'package:giza_server/routes/file_routes.dart';
import 'package:giza_server/routes/health_routes.dart';
import 'package:giza_server/routes/notification_routes.dart';
import 'package:giza_server/utils/auth_service.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8060;
  final serverDb = ServerDatabase.open();

  final app = Router()
    ..mount('/', healthRoutes().call)
    ..mount('/', configRoutes(serverDb).call)
    ..mount('/', auditRoutes(serverDb).call)
    ..mount('/', carRoutes(serverDb).call)
    ..mount('/', notificationRoutes(serverDb).call)
    ..mount('/', fileRoutes(serverDb).call);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(AuthService.middleware(serverDb))
      .addHandler(app.call);

  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
  print(
    'GIZA AuditFlow API Server running on http://${server.address.address}:${server.port}',
  );

  ProcessSignal.sigint.watch().listen((_) async {
    await server.close(force: true);
    serverDb.close();
    exit(0);
  });
}
