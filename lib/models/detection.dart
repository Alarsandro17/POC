class Detection {
  final List<dynamic> bbox;
  final String label;
  final double score;

  Detection({
    required this.bbox,
    required this.label,
    required this.score,
  });

  factory Detection.fromJson(Map<String, dynamic> json) {
    return Detection(
      bbox: json['bbox'],
      label: json['class'] as String,
      score: (json['score'] as num).toDouble(),
    );
  }
}
