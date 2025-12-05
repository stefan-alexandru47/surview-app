import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'http://192.168.1.220:8000';

  static Future<Map<String, dynamic>> uploadVideo(File videoFile) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
    
    request.files.add(
      await http.MultipartFile.fromPath(
        'video',
        videoFile.path,
        filename: videoFile.path.split('/').last,
      ),
    );

    var response = await request.send();
    final responseString = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return json.decode(responseString);
    } else {
      throw Exception('Failed to upload video: ${response.statusCode}');
    }
  }
}