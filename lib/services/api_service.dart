import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  // For Android emulator on same PC: use 10.0.2.2
  // For physical device: use your PC's local IP (e.g., 192.168.1.100)
  // For iOS simulator: use localhost
  static const String baseUrl = 'http://192.168.56.1:3000'; // change as needed

  Future<Map<String, dynamic>> mintCertificate({
    required String eventId,
    required String eventName,
    required String attendeeName,
    required String attendeePublicKey,
    required String metadataUri,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/mint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'eventId': eventId,
        'eventName': eventName,
        'attendeeName': attendeeName,
        'attendeePublicKey': attendeePublicKey,
        'metadataUri': metadataUri,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> verifyCertificate(String eventId, String attendeePublicKey) async {
    final uri = Uri.parse('$baseUrl/verify?eventId=$eventId&attendeePublicKey=$attendeePublicKey');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }
}