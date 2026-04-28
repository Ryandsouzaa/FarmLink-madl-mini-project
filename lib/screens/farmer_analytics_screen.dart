import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/farmer_orders_service_factory.dart';
import '../state/farmer_analytics_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/local_analytics_insight_widget.dart';

class FarmerAnalyticsScreen extends StatefulWidget {
  const FarmerAnalyticsScreen({super.key});

  static const String routeName = '/farmer-analytics';

  @override
  State<FarmerAnalyticsScreen> createState() => _FarmerAnalyticsScreenState();
}

class _FarmerAnalyticsScreenState extends State<FarmerAnalyticsScreen> {
  late final FarmerAnalyticsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmerAnalyticsController(
      ordersService: buildFarmerOrdersService(),
    );
    _controller.loadAnalytics();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Analytics Dashboard',
              style: TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.textDark),
          ),
          body: Container(
            decoration: appBackground,
            child: SafeArea(
              child: _controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _controller.errorMessage != null
                  ? Center(child: Text(_controller.errorMessage!))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (!_controller.isLoading && _controller.weeklySales.isNotEmpty) ...[
                            LocalAnalyticsInsightWidget(
                              weeklySales: _controller.weeklySales,
                              topCrops: _controller.topCrops,
                            ),
                            const SizedBox(height: 16),
                          ],
                          const Text(
                            'Sales Overview (Last 7 Days)',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 300,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: LineChart(
                              LineChartData(
                                gridData: FlGridData(show: false),
                                titlesData: FlTitlesData(
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget:
                                          (double value, TitleMeta meta) {
                                            const List<String> days = <String>[
                                              'Mon',
                                              'Tue',
                                              'Wed',
                                              'Thu',
                                              'Fri',
                                              'Sat',
                                              'Sun',
                                            ];
                                            if (value.toInt() >= 0 &&
                                                value.toInt() < days.length) {
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 8.0,
                                                ),
                                                child: Text(
                                                  days[value.toInt()],
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.textGrey,
                                                  ),
                                                ),
                                              );
                                            }
                                            return const SizedBox();
                                          },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (double value, TitleMeta meta) {
                                        return Text(
                                          value.toInt().toString(),
                                          style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                lineTouchData: LineTouchData(
                                  touchTooltipData: LineTouchTooltipData(
                                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                                      return touchedSpots.map((LineBarSpot spot) {
                                        return LineTooltipItem(
                                          'RS ${spot.y.toStringAsFixed(0)}',
                                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        );
                                      }).toList();
                                    },
                                  ),
                                ),
                                lineBarsData: <LineChartBarData>[
                                  LineChartBarData(
                                    spots: _controller.weeklySales.isEmpty
                                        ? const <FlSpot>[]
                                        : [
                                            for (
                                              int i = 0;
                                              i <
                                                  _controller
                                                      .weeklySales
                                                      .length;
                                              i++
                                            )
                                              FlSpot(
                                                i.toDouble(),
                                                _controller
                                                    .weeklySales[i]
                                                    .sales,
                                              ),
                                          ],
                                    isCurved: true,
                                    color: AppColors.primary,
                                    barWidth: 4,
                                    isStrokeCapRound: true,
                                    dotData: FlDotData(show: true),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary.withValues(alpha: 0.4),
                                          Colors.transparent,
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Top Performing Crops',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 250,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: _controller.topCrops.isEmpty
                                ? const Center(child: Text('No crops sold yet'))
                                : BarChart(
                                    BarChartData(
                                      alignment: BarChartAlignment.spaceAround,
                                      maxY: _controller.topCrops.isEmpty
                                          ? 100
                                          : _controller.topCrops
                                                    .map(
                                                      (c) => c.quantitySold
                                                          .toDouble(),
                                                    )
                                                    .reduce(
                                                      (a, b) => a > b ? a : b,
                                                    ) *
                                                1.2,
                                      barTouchData: BarTouchData(
                                        enabled: true,
                                        touchTooltipData: BarTouchTooltipData(
                                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                            return BarTooltipItem(
                                              '${rod.toY.toInt()} kg',
                                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            );
                                          },
                                        ),
                                      ),
                                      titlesData: FlTitlesData(
                                        show: true,
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget:
                                                (double value, TitleMeta meta) {
                                                  if (value.toInt() >= 0 &&
                                                      value.toInt() <
                                                          _controller
                                                              .topCrops
                                                              .length) {
                                                    return Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 8.0,
                                                          ),
                                                      child: Text(
                                                        _controller
                                                                    .topCrops[value
                                                                        .toInt()]
                                                                    .name
                                                                    .length >
                                                                8
                                                            ? '${_controller.topCrops[value.toInt()].name.substring(0, 5)}...'
                                                            : _controller
                                                                  .topCrops[value
                                                                      .toInt()]
                                                                  .name,
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          color: AppColors
                                                              .textGrey,
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                  return const SizedBox();
                                                },
                                          ),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 30,
                                            getTitlesWidget: (double value, TitleMeta meta) {
                                              return Text(
                                                value.toInt().toString(),
                                                style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
                                              );
                                            },
                                          ),
                                        ),
                                        topTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                        rightTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                      ),
                                      borderData: FlBorderData(show: false),
                                      barGroups: <BarChartGroupData>[
                                        for (
                                          int i = 0;
                                          i < _controller.topCrops.length;
                                          i++
                                        )
                                          BarChartGroupData(
                                            x: i,
                                            barRods: <BarChartRodData>[
                                              BarChartRodData(
                                                toY: _controller
                                                    .topCrops[i]
                                                    .quantitySold
                                                    .toDouble(),
                                                gradient: const LinearGradient(
                                                  colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                                                  begin: Alignment.bottomCenter,
                                                  end: Alignment.topCenter,
                                                ),
                                                width: 18,
                                                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
