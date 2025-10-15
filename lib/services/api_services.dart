// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stat.dart';

class ApiService {
  // Cambia la URL según tu entorno:
  // - Android emulator: 10.0.2.2
  // - iOS simulator: 127.0.0.1
  // - Dispositivo real: http://<IP_LOCAL_PC>:3000
  static const String baseUrl = 'http://10.0.2.2/get_stats.php';

  Future<List<Stat>> fetchStats() async {
    final uri = Uri.parse(baseUrl);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((e) => Stat.fromJson(e)).toList();
    } else {
      throw Exception('Error al obtener datos: ${response.statusCode}');
    }
  }
}
