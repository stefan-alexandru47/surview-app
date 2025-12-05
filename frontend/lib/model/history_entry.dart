class HistoryEntry {
  final String id;
  final String videoUrl;
  final int framesProcessed;
  final double crackCoverage;
  final double hazardIndex;
  final DateTime timestamp;
  final String fileName;

  HistoryEntry({
    required this.id,
    required this.videoUrl,
    required this.framesProcessed,
    required this.crackCoverage,
    required this.hazardIndex,
    required this.timestamp,
    required this.fileName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'videoUrl': videoUrl,
      'framesProcessed': framesProcessed,
      'crackCoverage': crackCoverage,
      'hazardIndex': hazardIndex,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'fileName': fileName,
    };
  }

  factory HistoryEntry.fromMap(Map<String, dynamic> map) {
    return HistoryEntry(
      id: map['id'],
      videoUrl: map['videoUrl'],
      framesProcessed: map['framesProcessed'],
      crackCoverage: map['crackCoverage'],
      hazardIndex: map['hazardIndex'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      fileName: map['fileName'],
    );
  }
}