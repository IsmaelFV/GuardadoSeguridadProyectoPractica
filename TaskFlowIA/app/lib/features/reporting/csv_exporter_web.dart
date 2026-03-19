// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:convert';
import 'dart:html' as html;

Future<String?> exportCsvFile({
  required String fileName,
  required String csv,
}) async {
  final html.Blob blob = html.Blob(
    <List<int>>[utf8.encode(csv)],
    'text/csv;charset=utf-8',
  );
  final String url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);
  return null;
}
