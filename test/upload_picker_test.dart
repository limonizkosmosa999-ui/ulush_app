import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/core/services/upload_picker.dart';

final class _File extends PlatformFile {
  _File(this.name, this.data, {this.reportedSize});
  @override
  final String name;
  final Uint8List data;
  final int? reportedSize;
  @override
  Uri get uri => Uri.parse('file:///test');
  @override
  Never get xFile => throw UnimplementedError();
  @override
  int? lengthSync() => reportedSize ?? data.length;
  @override
  Future<int?> length() async => lengthSync();
  @override
  Future<Uint8List> readAsBytes() async => data;
  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(data);
}

class _Picker extends FilePickerPlatform {
  List<PlatformFile> files = [];

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async =>
      files.firstOrNull;

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async =>
      files;
}

void main() {
  late FilePickerPlatform original;
  late _Picker picker;
  setUp(() {
    original = FilePickerPlatform.instance;
    picker = _Picker();
    FilePickerPlatform.instance = picker;
  });
  tearDown(() => FilePickerPlatform.instance = original);

  test('cancel preserves the previous selection', () async {
    expect(await pickUploads(documents: true), isNull);
    expect(await pickUploads(documents: false), isNull);
  });

  test('accepts a PDF document and rejects it as a photo', () async {
    picker.files = [
      _File('receipt.pdf', Uint8List.fromList('%PDF-1'.codeUnits))
    ];
    final files = await pickUploads(documents: true);
    expect(files!.single.mimeType, 'application/pdf');
    await expectLater(pickUploads(documents: false), throwsFormatException);
  });

  test('rejects invalid signatures, oversized files and too many files',
      () async {
    picker.files = [
      _File('photo.png', Uint8List.fromList([1, 2, 3]))
    ];
    await expectLater(pickUploads(documents: false), throwsFormatException);
    picker.files = [
      _File('photo.png', Uint8List(1), reportedSize: maxUploadBytes + 1)
    ];
    await expectLater(pickUploads(documents: false), throwsFormatException);
    picker.files = List.generate(
        6, (_) => _File('receipt.pdf', Uint8List.fromList('%PDF-'.codeUnits)));
    await expectLater(pickUploads(documents: true), throwsFormatException);
  });
}
