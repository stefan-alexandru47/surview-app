import 'package:flutter/material.dart';
import 'package:flutter_dashboard/pages/history/history_page.dart';
import 'package:flutter_dashboard/widgets/menu.dart';
import 'package:flutter_dashboard/responsive.dart';
import 'package:flutter_dashboard/pages/home/widgets/activity_details_card.dart';
import 'package:flutter_dashboard/pages/home/widgets/line_chart_card.dart';
import 'package:flutter_dashboard/pages/home/widgets/video_preview_card.dart';

class DashBoard extends StatefulWidget {
  const DashBoard({super.key});

  @override
  State<DashBoard> createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<ActivityDetailsCardState> _activityDetailsCardKey = GlobalKey<ActivityDetailsCardState>();
  
  List<double> crackDensityData = [];
  double _currentCoveragePercentage = 0.0;
  int _currentPageIndex = 1; // 1 = Dashboard, 2 = History

  void _updateChartData(List<double> newData) {
    setState(() {
      crackDensityData = newData;
    });
  }

  void _updateCoveragePercentage(double coveragePercentage) {
    setState(() {
      _currentCoveragePercentage = coveragePercentage;
    });
    _activityDetailsCardKey.currentState?.updateHazardIndex(coveragePercentage);
  }

  void _onMenuItemSelected(int index) {
    setState(() {
      _currentPageIndex = index;
    });
    _scaffoldKey.currentState?.closeDrawer();
  }

  Widget _buildDashboardContent() {
    SizedBox height(BuildContext context) => SizedBox(
          height: Responsive.isDesktop(context) ? 30 : 20,
        );

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.isMobile(context) ? 15 : 18),
        child: Column(
          children: [
            VideoCard(
              activityDetailsCardKey: _activityDetailsCardKey,
              onChartDataUpdate: _updateChartData,
              onCoverageUpdate: _updateCoveragePercentage,
            ),
            height(context),
            ActivityDetailsCard(
              key: _activityDetailsCardKey,
              initialCoveragePercentage: _currentCoveragePercentage,
            ),
            height(context),
            LineChartCard(
              initialData: crackDensityData,
            ),
            height(context),
          ],
        ),
      ),
    );
  }

  Widget _getCurrentPage() {
    switch (_currentPageIndex) {
      case 1: // Dashboard
        return _buildDashboardContent();
      case 2: // History
        return const HistoryPage();
      default:
        return _buildDashboardContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color.fromARGB(255, 40, 40, 40),
      drawer: !Responsive.isDesktop(context) 
          ? SizedBox(
              width: 220,
              child: Menu(
                scaffoldKey: _scaffoldKey,
                onItemSelected: _onMenuItemSelected,
                selectedIndex: _currentPageIndex,
              ),
            ) 
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (Responsive.isDesktop(context))
              SizedBox(
                width: 220,
                child: Menu(
                  scaffoldKey: _scaffoldKey,
                  onItemSelected: _onMenuItemSelected,
                  selectedIndex: _currentPageIndex,
                ),
              ),
            Expanded(
              // REMOVED the SingleChildScrollView from here
              child: _getCurrentPage(),
            ),
          ],
        ),
      ),
    );
  }
}