import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

// Firestore is only needed for your DB service, not here, but you can keep the const.
const String USER_COLLECTION = "Users";

class CloudStorageService {
  // Cloudinary config
  static const String _cloudName = "dw5jl0yiq";
  static const String _uploadPreset = "flutter_unsigned";

  CloudStorageService();

  // Upload user image to Cloudinary
  Future<String?> uploadUserImage(PlatformFile file) async {
    if (file.path == null) return null;

    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$_cloudName/image/upload",
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path!,
          filename: file.name,
        ),
      );

    final response = await request.send();

    if (response.statusCode == 200) {
      final responseData =
      jsonDecode(await response.stream.bytesToString());
      return responseData['secure_url'];
    } else {
      final errorBody = await response.stream.bytesToString();
      print(
          'Cloudinary upload failed: ${response.statusCode} -> $errorBody');
      return null;
    }
  }

  // Optional: upload chat image to Cloudinary
  Future<String?> uploadChatImage(PlatformFile file) async {
    if (file.path == null) return null;

    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$_cloudName/image/upload",
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path!,
          filename: file.name,
        ),
      );

    final response = await request.send();

    if (response.statusCode == 200) {
      final responseData =
      jsonDecode(await response.stream.bytesToString());
      return responseData['secure_url'];
    } else {
      final errorBody = await response.stream.bytesToString();
      print(
          'Cloudinary upload failed: ${response.statusCode} -> $errorBody');
      return null;
    }
  }

  // Save chat image to storage
  Future<String?> saveChatImageToStorage({
    required String chatId,
    required String fileName,
    required String filePath,
  }) async {
    PlatformFile file = PlatformFile(
      name: fileName,
      path: filePath,
      size: 0, // Size can be set if known, but not required for upload
    );
    return await uploadChatImage(file);
  }
}
