import 'package:flutter/material.dart';
import 'package:flutter_dashboard/history_service.dart';
import 'package:flutter_dashboard/widgets/custom_card.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final historyEntries = HistoryService().historyEntries;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 40, 40, 40),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Upload History",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            if (historyEntries.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    "No video uploads yet",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: historyEntries.length,
                  itemBuilder: (context, index) {
                    final entry = historyEntries[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: CustomCard(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // File name and timestamp
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.fileName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    _formatDate(entry.timestamp),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              
                              // Stats section
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildStatItem("Frames Processed", "${entry.framesProcessed}"),
                                      _buildStatItem("Crack Coverage", "${entry.crackCoverage.toStringAsFixed(2)}%"),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildStatItem("Hazard Index", "${entry.hazardIndex.toStringAsFixed(2)}%"),
                                      _buildStatItem("Video URL", _truncateUrl(entry.videoUrl)),
                                    ],
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 8),
                              
                              // View Video button
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    _showVideoDialog(context, entry.videoUrl);
                                  },
                                  icon: const Icon(Icons.play_arrow, size: 16),
                                  label: const Text("View Video"),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFFFF8C32),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.month}/${date.day}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  String _truncateUrl(String url) {
    if (url.length <= 30) return url;
    return "${url.substring(0, 15)}...${url.substring(url.length - 12)}";
  }

  void _showVideoDialog(BuildContext context, String videoUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF171821),
        title: const Text(
          "Video URL",
          style: TextStyle(color: Colors.white),
        ),
        content: SelectableText(
          videoUrl,
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }
}