import 'package:gitbut_user_finder/models/git_hub_users_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class GithubService {
  static const String baseUrl = 'https://api.github.com/users';

  // Fetch user data by username
  static Future<GithubUser> getUserByUsername(String username) async {
    try {
      // Build the URL
      final url = Uri.parse('$baseUrl/$username');

      print('📡 Fetching from: $url');

      // Make the GET request
      final response = await http.get(url);

      print('📦 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      // Check if request was successful
      if (response.statusCode == 200) {
        // Parse JSON
        final json = jsonDecode(response.body);
        print('✅ Successfully parsed JSON');
        return GithubUser.fromJson(json);
      } else if (response.statusCode == 404) {
        // User not found
        throw Exception('User not found');
      } else {
        throw Exception('Failed to load user: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error: $e');
      throw Exception('Error: $e');
    }
  }
}
