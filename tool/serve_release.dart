// Serves the release web build (build/web) with gzip and cache revalidation.
//
//   C:\src\flutter\bin\flutter.bat build web
//   C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe run tool/serve_release.dart
//
// Optional arguments: [port] [directory]. Defaults: 5055 build/web.
// Listens on localhost only.
import 'dart:io';

const _types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.ico': 'image/x-icon',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff2': 'font/woff2',
  '.bin': 'application/octet-stream',
  '.symbols': 'text/plain; charset=utf-8',
};

Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.parse(args[0]) : 5055;
  final root = Directory(args.length > 1 ? args[1] : 'build/web').absolute;
  if (!root.existsSync()) {
    stderr.writeln('No build at ${root.path}. Run "flutter build web" first.');
    exitCode = 1;
    return;
  }
  final rootPath = root.resolveSymbolicLinksSync();

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  // gzip for any client that sends Accept-Encoding: gzip.
  server.autoCompress = true;
  stdout.writeln('Serving $rootPath at http://localhost:$port');

  await for (final request in server) {
    try {
      await _handle(request, rootPath);
    } catch (e) {
      stderr.writeln('Error serving ${request.uri.path}: $e');
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {}
    }
  }
}

Future<void> _handle(HttpRequest request, String rootPath) async {
  final res = request.response;
  if (request.method != 'GET' && request.method != 'HEAD') {
    res.statusCode = HttpStatus.methodNotAllowed;
    await res.close();
    return;
  }

  var path = Uri.decodeComponent(request.uri.path);
  if (path.endsWith('/')) path += 'index.html';
  var file = File('$rootPath${Platform.pathSeparator}'
      '${path.replaceAll('/', Platform.pathSeparator)}');

  // Refuse anything that resolves outside the build folder ("..", etc.).
  final resolved =
      File.fromUri(file.absolute.uri.normalizePath()).path.toLowerCase();
  final rootLower = rootPath.toLowerCase();
  if (resolved != rootLower &&
      !resolved.startsWith('$rootLower${Platform.pathSeparator}')) {
    res.statusCode = HttpStatus.forbidden;
    await res.close();
    return;
  }

  // Unknown paths get the app, so deep links still load.
  if (!file.existsSync()) {
    file = File('$rootPath${Platform.pathSeparator}index.html');
  }

  final stat = file.statSync();
  final modified = stat.modified.toUtc();
  final since = request.headers.ifModifiedSince;
  final ext = _extension(file.path);

  res.headers
    ..contentType = ContentType.parse(_types[ext] ?? 'application/octet-stream')
    ..set(HttpHeaders.lastModifiedHeader, HttpDate.format(modified))
    // File names are not content-hashed, so always revalidate. Unchanged
    // files come back as a tiny 304.
    ..set(HttpHeaders.cacheControlHeader, 'no-cache')
    ..set('X-Content-Type-Options', 'nosniff');

  if (since != null &&
      !modified.isAfter(since.add(const Duration(seconds: 1)))) {
    res.statusCode = HttpStatus.notModified;
    await res.close();
    return;
  }

  if (request.method == 'HEAD') {
    await res.close();
    return;
  }
  await res.addStream(file.openRead());
  await res.close();
}

String _extension(String path) {
  final dot = path.lastIndexOf('.');
  return dot < 0 ? '' : path.substring(dot).toLowerCase();
}
