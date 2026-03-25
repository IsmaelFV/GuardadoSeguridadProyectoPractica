import 'dart:io';

Future<String?> exportCsvFile({
  required String fileName,
  required String csv,
}) async {
  final String separator = Platform.pathSeparator;
  final File file = File('${Directory.systemTemp.path}$separator$fileName');
  await file.writeAsString(csv, flush: true);
  return file.path;
}
