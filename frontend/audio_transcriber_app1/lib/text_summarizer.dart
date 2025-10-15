import 'dart:convert';
import 'package:http/http.dart' as http;

class TextSummarizer {
  static Future<String?> summarize(String inputText) async {
    if (inputText.trim().isEmpty) return null;

    try {
      final url = Uri.parse("http://192.168.139.39:8000/api/summarize/"); // غيّر الرابط حسب شبكتك
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": inputText}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);/////
        return data["summary"];
      } else {
        print("Server error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }
  static Future<String?> exSummarize(String inputText) async {
    if (inputText.trim().isEmpty) return null;

    try {
      final url = Uri.parse("http://192.168.139.39:8000/api/extractive-summary/"); // غيّر الرابط حسب شبكتك
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": inputText}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);/////
        return data["summary"];
      } else {
        print("Server error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }
}
