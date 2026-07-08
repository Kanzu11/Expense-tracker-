class Budget {
  final double limit;
  final double warningThreshold; // e.g., 0.8 for 80%

  Budget({
    required this.limit,
    this.warningThreshold = 0.8,
  });

  Map<String, dynamic> toJson() => {
        'limit': limit,
        'warningThreshold': warningThreshold,
      };

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        limit: (json['limit'] as num).toDouble(),
        warningThreshold: (json['warningThreshold'] as num?)?.toDouble() ?? 0.8,
      );
}
