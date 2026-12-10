import 'dart:convert';

import 'package:http/http.dart' as http;

class Api {
  Future<dynamic> get({
    required String url,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{
      if (token != null) 'Authorization': 'Bearer $token',
      ...?extraHeaders,
    };

    final response = await http.get(Uri.parse(url), headers: headers);

    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception(
      'there is a problem with status code ${response.statusCode} with body ${response.body}',
    );
  }

  Future<dynamic> post({
    required String url,
    required dynamic body,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{
      if (token != null) 'Authorization': 'Bearer $token',
      ...?extraHeaders,
    };

    final response = await http.post(
      Uri.parse(url),
      body: body,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception(
      'there is a problem with status code ${response.statusCode} with body ${response.body}',
    );
  }

  Future<dynamic> put({
    required String url,
    required dynamic body,
    String? token,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/x-www-form-urlencoded',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final response = await http.put(
      Uri.parse(url),
      body: body,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception(
      'there is a problem with status code ${response.statusCode} with body ${response.body}',
    );
  }
}
