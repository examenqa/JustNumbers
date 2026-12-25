import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

/// App-owned seam for the plugin's static API, so native pickers remain
/// replaceable in production-shell tests without altering plugin globals.
class FilePickerGateway {
  static FilePickerGateway platform = FilePickerGateway();

  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool withData = false,
  }) => FilePicker.pickFiles(
    dialogTitle: dialogTitle,
    type: type,
    allowedExtensions: allowedExtensions,
    withData: withData,
    allowMultiple: false,
  );

  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
  }) => FilePicker.saveFile(
    dialogTitle: dialogTitle,
    fileName: fileName,
    type: type,
    allowedExtensions: allowedExtensions,
    bytes: bytes,
  );
}
