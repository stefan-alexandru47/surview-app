import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dashboard/widgets/custom_card.dart';
import 'package:video_player/video_player.dart';
import 'dart:convert';
import 'package:flutter_dashboard/pages/home/widgets/activity_details_card.dart';
import 'package:flutter_dashboard/history_service.dart'; // Add this import
import 'package:flutter_dashboard/model/history_entry.dart'; // Add this import

class VideoCard extends StatefulWidget {
  final GlobalKey<ActivityDetailsCardState> activityDetailsCardKey;
  final Function(List<double>)? onChartDataUpdate;
  final Function(double)? onCoverageUpdate;
  
  const VideoCard({
    super.key, 
    required this.activityDetailsCardKey,
    this.onChartDataUpdate,
    this.onCoverageUpdate,
  });

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  static const accentColor = Color(0xFFFF8C32);
  static const platform = MethodChannel('custom_file_picker');

  VideoPlayerController? _controller;
  String? videoUrl;
  bool isUploading = false;
  List<double> crackDensityData = [];

  Future<void> _pickFile() async {
    try {
      final String? filePath = await platform.invokeMethod('pickFile');
      if (filePath == null) return;

      setState(() => isUploading = true);

      final uri = Uri.parse("http://change-this-to-your-ip:8000/upload");
      final request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath('video', filePath));

      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: $resBody');

      if (response.statusCode == 200) {
        final responseJson = jsonDecode(resBody);
        debugPrint('Parsed JSON: $responseJson');

        final processedUrl = responseJson["processed_url"];
        
        double coveragePercentage = 0.0;
        List<double> crackDensityPerFrame = [];
        
        if (responseJson["stats"] != null && responseJson["stats"] is Map) {
          final stats = responseJson["stats"] as Map<String, dynamic>;
          if (stats["coverage_percentage"] != null) {
            coveragePercentage = (stats["coverage_percentage"] as num).toDouble();
          }
          
          if (stats["crack_density_per_frame"] != null && stats["crack_density_per_frame"] is List) {
            crackDensityPerFrame = List<double>.from(stats["crack_density_per_frame"]);
          }
        }

        debugPrint('Processed URL: $processedUrl');
        debugPrint('Coverage Percentage: $coveragePercentage');
        debugPrint('Crack Density Frames: ${crackDensityPerFrame.length}');

        // ========== ADD HISTORY ENTRY ==========
        final historyEntry = HistoryEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          videoUrl: processedUrl,
          framesProcessed: crackDensityPerFrame.length,
          crackCoverage: coveragePercentage,
          hazardIndex: coveragePercentage, // Using coverage as hazard index
          timestamp: DateTime.now(),
          fileName: filePath.split('/').last,
        );
        
        HistoryService().addHistoryEntry(historyEntry);
        debugPrint('History entry saved: ${historyEntry.fileName}');
        // ========== END HISTORY ENTRY ==========

        // Call the coverage update callback first
        if (widget.onCoverageUpdate != null) {
          widget.onCoverageUpdate!(coveragePercentage);
        }

        // Then update the activity details card directly (as backup)
        widget.activityDetailsCardKey.currentState?.updateHazardIndex(coveragePercentage);

        // Update chart data
        setState(() {
          crackDensityData = crackDensityPerFrame;
        });
        
        // Notify parent about chart data update
        if (widget.onChartDataUpdate != null) {
          widget.onChartDataUpdate!(crackDensityPerFrame);
        }

        if (processedUrl != null && processedUrl is String) {
          setState(() => videoUrl = processedUrl);
          _initializeAndPlay(processedUrl);
        } else {
          debugPrint('Invalid processed URL: $processedUrl');
        }
      } else {
        debugPrint('Upload failed: ${response.statusCode}');
        debugPrint('Response body: $resBody');
      }
    } on PlatformException catch (e) {
      debugPrint('File pick error: $e');
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      setState(() => isUploading = false);
    }
  }

  Future<void> _initializeAndPlay(String url) async {
    try {
      _controller?.dispose();
      _controller = VideoPlayerController.network(url)
        ..addListener(() {
          setState(() {});
        })
        ..setLooping(true);
      
      await _controller!.initialize();
      setState(() {});
      _controller!.play();
    } catch (e) {
      debugPrint('Error initializing video: $e');
    }
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
  }

  void _replay() {
    if (_controller == null) return;
    _controller!.seekTo(Duration.zero);
    _controller!.play();
    setState(() {});
  }

  void _forward() {
    if (_controller == null) return;
    final currentPosition = _controller!.value.position;
    final newPosition = currentPosition + const Duration(seconds: 10);
    final maxPosition = _controller!.value.duration;
    
    if (newPosition < maxPosition) {
      _controller!.seekTo(newPosition);
    } else {
      _controller!.seekTo(maxPosition);
    }
    setState(() {});
  }

  void _playLastVideo() {
    if (videoUrl != null) {
      _initializeAndPlay(videoUrl!);
    } else {
      debugPrint('No previous video URL found.');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Video Preview",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_controller != null && _controller!.value.isInitialized)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: VideoPlayer(_controller!),
                    )
                  else if (videoUrl != null)
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_circle_outline,
                            size: 60, color: accentColor),
                        SizedBox(height: 10),
                        Text(
                          "Tap play to start video",
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    )
                  else
                    const Icon(Icons.play_circle_outline,
                        size: 60, color: accentColor),
                  
                  if (videoUrl != null && (_controller == null || !_controller!.value.isInitialized))
                    Positioned(
                      child: ElevatedButton.icon(
                        onPressed: _playLastVideo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 16),
                        ),
                        icon: const Icon(Icons.play_arrow, color: Colors.white),
                        label: const Text(
                          "Play Processed Video",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  
                  if (_controller != null && _controller!.value.isInitialized)
                    Positioned(
                      bottom: 35,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.replay_10_outlined,
                                color: Colors.white, size: 30),
                            onPressed: _replay,
                          ),
                          IconButton(
                            icon: Icon(
                              _controller!.value.isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_fill,
                              color: Colors.white,
                              size: 45,
                            ),
                            onPressed: _togglePlayPause,
                          ),
                          IconButton(
                            icon: const Icon(Icons.forward_10_outlined,
                                color: Colors.white, size: 30),
                            onPressed: _forward,
                          ),
                        ],
                      ),
                    ),
                  if (_controller != null && _controller!.value.isInitialized)
                    Positioned(
                      bottom: 5,
                      left: 0,
                      right: 0,
                      child: VideoProgressIndicator(
                        _controller!,
                        allowScrubbing: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        colors: const VideoProgressColors(
                          playedColor: accentColor,
                          backgroundColor: Colors.black26,
                          bufferedColor: Colors.white70,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: isUploading ? null : _pickFile,
              style: ElevatedButton.styleFrom(backgroundColor: accentColor),
              icon: isUploading
                  ? const CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2)
                  : const Icon(Icons.upload_file, color: Colors.white),
              label: Text(
                isUploading ? "Uploading..." : "Upload Video",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          if (crackDensityData.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Chart Data: ${crackDensityData.length} frames processed",
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                ],
              ),
            ),
          if (videoUrl != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Video URL: ${videoUrl!.length > 50 ? '${videoUrl!.substring(0, 50)}...' : videoUrl!}",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Status: ${_controller != null && _controller!.value.isInitialized ? 'Video Loaded' : 'Ready to Play'}",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}