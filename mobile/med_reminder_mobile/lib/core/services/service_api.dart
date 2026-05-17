import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../constantes/constantes_app.dart';

final serviceApiProvider = Provider<ServiceApi>((ref) {
  return ServiceApi();
});

class ServiceApi {
  Future<Map<String, dynamic>> get(String endpoint) async {
    final url = Uri.parse('${ConstantesApp.urlApi}$endpoint');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw Exception(data['detail'] ?? 'Erreur serveur');
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final url = Uri.parse('${ConstantesApp.urlApi}$endpoint');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw Exception(data['detail'] ?? 'Erreur serveur');
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, [
    Map<String, dynamic>? body,
  ]) async {
    final url = Uri.parse('${ConstantesApp.urlApi}$endpoint');

    try {
      final response = await http
          .put(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body ?? {}),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw Exception(data['detail'] ?? 'Erreur serveur');
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    final url = Uri.parse('${ConstantesApp.urlApi}$endpoint');

    try {
      final response =
          await http.delete(url).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw Exception(data['detail'] ?? 'Erreur serveur');
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }
}