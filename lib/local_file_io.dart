import 'dart:io';

Future<void> deleteFileIfExists(String path) async {
  if (path.isEmpty || path.startsWith('blob:')) return;
  final File file = File(path);
  if (await file.exists()) await file.delete();
}

bool fileExistsSync(String path) {
  if (path.isEmpty || path.startsWith('blob:')) return false;
  return File(path).existsSync();
}
