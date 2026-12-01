import 'package:web/web.dart' as web;

/// Saves [contents] with the browser's download prompt. The filename's
/// extension decides whether the note is a `.md` or a `.txt`.
void downloadTextFile(String filename, String contents) {
  final web.HTMLAnchorElement anchor = web.HTMLAnchorElement()
    ..href = 'data:text/plain;charset=utf-8,${Uri.encodeComponent(contents)}'
    ..download = filename;
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}
