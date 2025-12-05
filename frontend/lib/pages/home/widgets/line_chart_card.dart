import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dashboard/widgets/custom_card.dart';

class LineChartCard extends StatefulWidget {
  final List<double> initialData;
  
  const LineChartCard({super.key, this.initialData = const []});

  @override
  State<LineChartCard> createState() => _LineChartCardState();
}

class _LineChartCardState extends State<LineChartCard> {
  List<FlSpot> spots = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialData.isNotEmpty) {
      updateSpots(widget.initialData);
    }
  }

  @override
  void didUpdateWidget(LineChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData) {
      updateSpots(widget.initialData);
    }
  }

  void updateSpots(List<double> cracksPerFrame) {
    if (cracksPerFrame.isEmpty) {
      setState(() {
        spots = [];
      });
      return;
    }

    // Simple compression: limit to 100 points maximum
    final maxPoints = 100;
    final compressedData = <double>[];
    
    if (cracksPerFrame.length <= maxPoints) {
      compressedData.addAll(cracksPerFrame);
    } else {
      final step = cracksPerFrame.length / maxPoints;
      for (int i = 0; i < maxPoints; i++) {
        final index = (i * step).round();
        if (index < cracksPerFrame.length) {
          compressedData.add(cracksPerFrame[index]);
        }
      }
    }

    // Normalize to use full 0-100 range
    final maxValue = compressedData.reduce((a, b) => a > b ? a : b);
    final normalizedData = compressedData.map((value) {
      if (maxValue == 0) return 0.0;
      return (value / maxValue) * 100;
    }).toList();

    // Create spots with integer Y values for cleaner display
    final newSpots = <FlSpot>[];
    for (int i = 0; i < normalizedData.length; i++) {
      newSpots.add(FlSpot(i.toDouble(), normalizedData[i].roundToDouble()));
    }

    setState(() {
      spots = newSpots;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Hazard Index",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 16 / 6,
            child: LineChart(
              LineChartData(
                lineTouchData: const LineTouchData(handleBuiltInTouches: true),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: spots.length > 4 ? (spots.length / 4) : 1,
                      getTitlesWidget: (value, meta) {
                        final positions = [0, spots.length / 4, spots.length / 2, 3 * spots.length / 4, spots.length - 1];
                        final labels = ['Start', '25%', '50%', '75%', 'End'];
                        
                        for (int i = 0; i < positions.length; i++) {
                          if ((value - positions[i]).abs() < 0.5) {
                            return SideTitleWidget(
                              child: Text(
                                labels[i], 
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 10,
                                ),
                              ),
                              meta: meta,
                              space: 8,
                            );
                          }
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 25,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final labels = {
                          0: '0',
                          25: '25',
                          50: '50', 
                          75: '75',
                          100: '100'
                        };
                        final label = labels[value.toInt()];
                        return label != null
                            ? Text(
                                label, 
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 10,
                                ),
                              )
                            : const SizedBox();
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: Theme.of(context).primaryColor,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Theme.of(context).primaryColor.withOpacity(0.5), Colors.transparent],
                      ),
                    ),
                    dotData: const FlDotData(show: false),
                    spots: spots.isNotEmpty ? spots : [FlSpot(0, 0)],
                  ),
                ],
                minX: 0,
                maxX: spots.isNotEmpty ? (spots.length - 1).toDouble() : 10,
                minY: 0,
                maxY: 100,
              ),
              duration: const Duration(milliseconds: 250),
            ),
          ),
        ],
      ),
    );
  }
}