import 'package:flutter/material.dart';
import 'package:flutter_dashboard/pages/home/widgets/header_widget.dart';
import 'package:flutter_dashboard/responsive.dart';
import 'package:flutter_dashboard/pages/home/widgets/activity_details_card.dart';
import 'package:flutter_dashboard/pages/home/widgets/bar_graph_card.dart';
import 'package:flutter_dashboard/pages/home/widgets/line_chart_card.dart';
import 'package:flutter_dashboard/pages/home/widgets/video_preview_card.dart';

class HomePage extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final List<double> crackDensityData;
  final Function(List<double>)? onChartDataUpdate;

  const HomePage({
    super.key, 
    required this.scaffoldKey,
    this.crackDensityData = const [],
    this.onChartDataUpdate,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ActivityDetailsCardState> _activityDetailsCardKey = GlobalKey<ActivityDetailsCardState>();
  double _currentCoveragePercentage = 0.0;

  void _updateCoveragePercentage(double coveragePercentage) {
    setState(() {
      _currentCoveragePercentage = coveragePercentage;
    });
    
    _activityDetailsCardKey.currentState?.updateHazardIndex(coveragePercentage);
  }

  @override
  Widget build(BuildContext context) {
    SizedBox height(BuildContext context) => SizedBox(
          height: Responsive.isDesktop(context) ? 30 : 20,
        );

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.isMobile(context) ? 15 : 18),
        child: Column(
          children: [
            SizedBox(
              height: Responsive.isMobile(context) ? 5 : 18,
            ),
            Header(scaffoldKey: widget.scaffoldKey),
            height(context),
            VideoCard(
              activityDetailsCardKey: _activityDetailsCardKey,
              onChartDataUpdate: widget.onChartDataUpdate,
              onCoverageUpdate: _updateCoveragePercentage,
            ),
            height(context),
            ActivityDetailsCard(
              key: _activityDetailsCardKey,
              initialCoveragePercentage: _currentCoveragePercentage,
            ),
            height(context),
            LineChartCard(
              initialData: widget.crackDensityData,
            ),
            height(context),
            BarGraphCard(),
            height(context),
          ],
        ),
      ),
    );
  }
}