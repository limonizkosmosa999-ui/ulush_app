import 'package:web/web.dart' as web;

void clearAuthUrl() {
  final uri = Uri.base;
  web.window.history
      .replaceState(null, '', uri.replace(query: '', fragment: '').toString());
}
