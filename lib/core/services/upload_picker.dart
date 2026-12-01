import 'package:file_picker/file_picker.dart';

import 'fundraiser_service.dart';

const maxUploadBytes = 5 * 1024 * 1024;

Future<List<UploadFile>?> pickUploads({required bool documents}) async {
  final extensions = documents
      ? ['jpg', 'jpeg', 'png', 'webp', 'pdf']
      : ['jpg', 'jpeg', 'png', 'webp'];
  final selected = documents
      ? await FilePicker.pickFiles(
          type: FileType.custom, allowedExtensions: extensions)
      : [
          await FilePicker.pickFile(
              type: FileType.custom, allowedExtensions: extensions)
        ].whereType<PlatformFile>().toList();
  if (selected.isEmpty) return null;
  if (selected.length > (documents ? 5 : 1)) {
    throw const FormatException('Можно выбрать не более 5 файлов.');
  }
  final files = <UploadFile>[];
  for (final file in selected) {
    final size = await file.length();
    if (size == null || size == 0 || size > maxUploadBytes) {
      throw const FormatException(
          'Каждый файл должен быть не больше 5 МБ и не быть пустым.');
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty || bytes.length > maxUploadBytes) {
      throw const FormatException(
          'Каждый файл должен быть не больше 5 МБ и не быть пустым.');
    }
    final ext = file.extension?.toLowerCase();
    final isJpeg = bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff;
    final isPng = bytes.length >= 8 &&
        [137, 80, 78, 71, 13, 10, 26, 10]
            .asMap()
            .entries
            .every((e) => bytes[e.key] == e.value);
    final isWebp = bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP';
    final isPdf = bytes.length >= 5 &&
        String.fromCharCodes(bytes.sublist(0, 5)) == '%PDF-';
    final (extension, mime) = switch (ext) {
      'jpg' || 'jpeg' when isJpeg => ('jpg', 'image/jpeg'),
      'png' when isPng => ('png', 'image/png'),
      'webp' when isWebp => ('webp', 'image/webp'),
      'pdf' when documents && isPdf => ('pdf', 'application/pdf'),
      _ => throw const FormatException(
          'Выберите корректный файл JPG, PNG, WEBP или PDF.'),
    };
    files.add(UploadFile(
        name: file.name, bytes: bytes, mimeType: mime, extension: extension));
  }
  return files;
}
