enum MarketPriceTrend { up, down, stable }

class MarketPrice {
  const MarketPrice({
    required this.id,
    required this.cropName,
    required this.pricePerKg,
    required this.trend,
    this.trendPercentage,
  });

  final String id;
  final String cropName;
  final double pricePerKg;
  final MarketPriceTrend trend;
  final double? trendPercentage;
}
