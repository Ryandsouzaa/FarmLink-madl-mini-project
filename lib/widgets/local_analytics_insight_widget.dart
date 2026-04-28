import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/app_environment.dart';
import '../state/farmer_analytics_controller.dart';

class LocalAnalyticsInsightWidget extends StatefulWidget {
  const LocalAnalyticsInsightWidget({
    super.key,
    required this.weeklySales,
    required this.topCrops,
  });

  final List<DailySales> weeklySales;
  final List<CropPerformance> topCrops;

  @override
  State<LocalAnalyticsInsightWidget> createState() =>
      _LocalAnalyticsInsightWidgetState();
}

class _LocalAnalyticsInsightWidgetState
    extends State<LocalAnalyticsInsightWidget> {
  bool _isLoading = false;
  String _insight = "Tap 'Generate AI Insight' to analyze your sales data.";
  String _errorMessage = "";
  String _selectedLanguage = 'English';

  final List<String> _languages = ['English', 'Hindi', 'Marathi', 'Tamil', 'Telugu'];

  Future<void> _generateInsight() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      final String apiKey = AppEnvironment.geminiApiKey;
      if (apiKey.isEmpty) {
        setState(() {
          _insight =
              "You had a great week with steady sales. Focus more on your top crops.";
          _isLoading = false;
        });
        return;
      }

      final model = GenerativeModel(
        model: 'gemini-flash-latest',
        apiKey: apiKey,
      );

      final String top = widget.topCrops.take(3).map((c) => '${c.name}: ${c.quantitySold} units').join(', ');
      final String sales = widget.weeklySales.map((s) => s.sales.toString()).join(', ');

      final prompt =
          'You are an expert farm sales analyst. Review these last 7 days of sales: [$sales], and top crops: [$top]. Provide your response in exactly 3 short sections using plain text (no markdown): \n1. Sales Trend Analysis\n2. Crop Performance\n3. Profit Suggestions\nMake each section concise. Respond STRICTLY in $_selectedLanguage language.';

      final response = await model.generateContent([Content.text(prompt)]);

      if (mounted) {
        setState(() {
          _insight = response.text?.trim() ?? "Data unavailable.";
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _insight = "Unable to fetch insight.";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5D0FE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: Color(0xFFC026D3), size: 24),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'AI Business Insight',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF701A75),
                  ),
                ),
              ),
              DropdownButton<String>(
                value: _selectedLanguage,
                icon: const Icon(Icons.language, size: 16),
                underline: const SizedBox(),
                style: const TextStyle(fontSize: 12, color: Color(0xFF701A75), fontWeight: FontWeight.bold),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedLanguage = newValue;
                    });
                  }
                },
                items: _languages.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _insight,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF4A044E),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _generateInsight,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC026D3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: _isLoading
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome, size: 16),
              label: Text(_isLoading ? 'Analyzing...' : 'Generate New Insight'),
            ),
          ),
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                'Error: $_errorMessage',
                style: const TextStyle(fontSize: 11, color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }
}