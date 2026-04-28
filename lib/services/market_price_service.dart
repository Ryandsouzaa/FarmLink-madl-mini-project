import '../models/market_price.dart';

abstract class MarketPriceService {
  Future<List<MarketPrice>> fetchLiveMarketPrices();
}
