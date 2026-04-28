import '../config/app_environment.dart';
import 'gemini_market_price_service.dart';
import 'market_price_service.dart';
import 'mock_market_price_service.dart';

MarketPriceService buildMarketPriceService() {
  if (AppEnvironment.geminiApiKey.isNotEmpty && !AppEnvironment.useMockBackend) {
    return GeminiMarketPriceService();
  }
  return MockMarketPriceService();
}
