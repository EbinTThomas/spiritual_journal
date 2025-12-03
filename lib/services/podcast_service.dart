import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/podcast_model.dart';

class PodcastService {
  static Future<PodcastData> loadPodcastData() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/podcast_data.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      return PodcastData.fromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to load podcast data: $e');
    }
  }
}
