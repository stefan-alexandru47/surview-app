import 'package:flutter/material.dart';
import 'package:flutter_dashboard/widgets/custom_card.dart';
import 'package:flutter_svg/svg.dart';

class ActivityDetailsCard extends StatefulWidget {
  final double initialCoveragePercentage;
  
  const ActivityDetailsCard({
    super.key, 
    this.initialCoveragePercentage = 0.0,
  });

  @override
  ActivityDetailsCardState createState() => ActivityDetailsCardState();
}

class ActivityDetailsCardState extends State<ActivityDetailsCard> {
  double _coveragePercentage = 0.0;

  @override
  void initState() {
    super.initState();
    _coveragePercentage = widget.initialCoveragePercentage;
  }

  void updateHazardIndex(double coveragePercentage) {
    if (mounted) {
      setState(() {
        _coveragePercentage = coveragePercentage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Container(
        height: 70, // Fixed height to prevent overflow
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            // Icon
            SvgPicture.asset(
              'assets/svg/hazard.svg',
              width: 24, // Smaller icon
              height: 24,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 12),
            
            // Text content
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "CRACK COVERAGE",
                    style: TextStyle(
                      fontSize: 12, // Smaller font
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2), // Reduced spacing
                  Text(
                    "${_coveragePercentage.toStringAsFixed(2)}%",
                    style: const TextStyle(
                      fontSize: 20, // Slightly smaller percentage
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            // Status indicator - simplified
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _getStatusColor(),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (_coveragePercentage < 5) return Colors.green;
    if (_coveragePercentage < 15) return Colors.orange;
    return Colors.red;
  }
}