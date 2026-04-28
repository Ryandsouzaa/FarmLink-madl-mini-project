import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/app_environment.dart';
import '../models/market_price.dart';
import 'market_price_service.dart';

class GeminiMarketPriceService implements MarketPriceService {
  @override
  Future<List<MarketPrice>> fetchLiveMarketPrices() async {
    final String apiKey = AppEnvironment.geminiApiKey;
    if (apiKey.isEmpty) {
      throw StateError('Gemini API key is required for live market prices.');
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-flash-latest',
        apiKey: apiKey,
      );

      final prompt = '''
You are an Indian agriculture market data service.
Provide current realistic wholesale prices per Kg for 4 common crops (e.g., Onion, Tomato, Potato, Rice).
Output strictly in valid JSON array format, where each object has:
- "id": string
- "cropName": string
- "pricePerKg": number
- "trend": string (either "up", "down", or "stable")
- "trendPercentage": number (optional, e.g. 5.5)
Do not include any markdown block ticks, just the raw JSON array.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final String rawText = response.text?.trim() ?? "[]";
      
      // Clean up markdown code block if generated
      String jsonText = rawText;
      if (jsonText.startsWith('```json')) {
        jsonText = jsonText.substring(7);
      } else if (jsonText.startsWith('```')) {
        jsonText = jsonText.substring(3);
      }
      if (jsonText.endsWith('```')) {
        jsonText = jsonText.substring(0, jsonText.length - 3);
      }
      jsonText = jsonText.trim();

      final List<dynamic> data = jsonDecode(jsonText) as List<dynamic>;

      return data.map((dynamic item) {
        final map = item as Map<String, dynamic>;
        
        MarketPriceTrend trend = MarketPriceTrend.stable;
        final String trendStr = (map['trend'] as String?)?.toLowerCase() ?? 'stable';
        if (trendStr == 'up') trend = MarketPriceTrend.up;
        if (trendStr == 'down') trend = MarketPriceTrend.down;

        return MarketPrice(
          id: map['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
          cropName: map['cropName']?.toString() ?? 'Unknown Crop',
          pricePerKg: (map['pricePerKg'] as num?)?.toDouble() ?? 0.0,
          trend: trend,
          trendPercentage: (map['trendPercentage'] as num?)?.toDouble(),
        );
      }).toList();

    } catch (e) {
      debugPrint('GeminiMarketPriceService error: $e');
      throw Exception('Failed to fetch live market prices');
    }
  }
}
