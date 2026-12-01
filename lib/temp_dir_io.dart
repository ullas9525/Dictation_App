import 'package:path_provider/path_provider.dart';

Future<String> temporaryDirectoryPath() async {
  final directory = await getTemporaryDirectory();
  return directory.path;
}
