class SkinAnalysisResult {
  final String skinType;
  final double confidence;
  final DateTime timestamp;
  SkinAnalysisResult({
    required this.skinType,
    required this.confidence,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'skinType': skinType,
    'confidence': confidence,
    'timestamp': timestamp.toIso8601String(),
  };

  factory SkinAnalysisResult.fromMap(Map map) => SkinAnalysisResult(
    skinType: map['skinType'],
    confidence: map['confidence'],
    timestamp: DateTime.parse(map['timestamp']),
  );
}
