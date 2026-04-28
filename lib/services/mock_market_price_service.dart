import '../models/market_price.dart';
import 'market_price_service.dart';

class MockMarketPriceService implements MarketPriceService {
  @override
  Future<List<MarketPrice>> fetchLiveMarketPrices() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return const <MarketPrice>[
      MarketPrice(
        id: '1',
        cropName: 'Red Onion',
        pricePerKg: 45.0,
        trend: MarketPriceTrend.down,
        trendPercentage: 2.5,
      ),
      MarketPrice(
        id: '2',
        cropName: 'Tomato',
        pricePerKg: 30.0,
        trend: MarketPriceTrend.up,
        trendPercentage: 5.0,
      ),
      MarketPrice(
        id: '3',
        cropName: 'Potato',
        pricePerKg: 25.0,
        trend: MarketPriceTrend.stable,
        trendPercentage: 0.0,
      ),
    ];
  }
}
