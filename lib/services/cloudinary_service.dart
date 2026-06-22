import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  // Replace these with your actual Cloudinary values
  static const String cloudName = 'dq5td24qq';
  static const String apiKey = '882861788618667';
  static const String apiSecret = 'Cp1AIqNDbAAs85qvkEGjFmTXhes';
  static const String uploadPreset = 'campus_app'; // we'll create this

  // Upload image
  static Future<String?> uploadImage(File imageFile) async {
    try {
      final url = Uri.parse(
          'https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      final request = http.MultipartRequest('POST', url);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(
          await http.MultipartFile.fromPath('file', imageFile.path));
      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final result = json.decode(String.fromCharCodes(responseData));
      return result['secure_url'];
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  // Upload video
  static Future<String?> uploadVideo(File videoFile) async {
    try {
      final url = Uri.parse(
          'https://api.cloudinary.com/v1_1/$cloudName/video/upload');
      final request = http.MultipartRequest('POST', url);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(
          await http.MultipartFile.fromPath('file', videoFile.path));
      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final result = json.decode(String.fromCharCodes(responseData));
      return result['secure_url'];
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }
}