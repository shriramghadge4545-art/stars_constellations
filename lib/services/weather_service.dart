import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  Future<int?> getCloudCover(double lat, double lng, DateTime date) async {
    try {
      // Open-Meteo API (Free, No Key)
      // Note: Historical data or long-range forecast might be limited.
      // We'll use the current forecast endpoint for near dates.

      final String dateStr = date.toIso8601String().split('T')[0];
      final url = Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&daily=cloud_cover_mean&timezone=auto&start_date=$dateStr&end_date=$dateStr');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['daily'] != null &&
            data['daily']['cloud_cover_mean'] != null &&
            (data['daily']['cloud_cover_mean'] as List).isNotEmpty) {
          return (data['daily']['cloud_cover_mean'][0] as num).toInt();
        }
      }
      return null;
    } catch (e) {
      debugPrint("Error fetching weather: $e");
      return null;
    }
  }
}
