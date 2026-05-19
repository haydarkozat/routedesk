enum IssueSeverity { critical, warning, info }

enum IssueCategory {
  motor,
  fren,
  lastik,
  elektrik,
  yakit,
  sogutma,
  transmisyon,
  diger,
}

class VehicleIssue {
  final String id;
  final IssueCategory category;
  final IssueSeverity severity;
  final String description;
  final DateTime timestamp;
  final bool isResolved;
  final String? technicianNote;

  VehicleIssue({
    required this.id,
    required this.category,
    required this.severity,
    required this.description,
    required this.timestamp,
    this.isResolved = false,
    this.technicianNote,
  });

  VehicleIssue copyWith({
    String? id,
    IssueCategory? category,
    IssueSeverity? severity,
    String? description,
    DateTime? timestamp,
    bool? isResolved,
    String? technicianNote,
  }) {
    return VehicleIssue(
      id: id ?? this.id,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      isResolved: isResolved ?? this.isResolved,
      technicianNote: technicianNote ?? this.technicianNote,
    );
  }

  String get severityLabel {
    switch (severity) {
      case IssueSeverity.critical:
        return 'Kritik';
      case IssueSeverity.warning:
        return 'Önemli';
      case IssueSeverity.info:
        return 'Bilgi';
    }
  }

  String get categoryLabel {
    switch (category) {
      case IssueCategory.motor:
        return 'Motor';
      case IssueCategory.fren:
        return 'Fren';
      case IssueCategory.lastik:
        return 'Lastik';
      case IssueCategory.elektrik:
        return 'Elektrik';
      case IssueCategory.yakit:
        return 'Yakıt';
      case IssueCategory.sogutma:
        return 'Soğutma';
      case IssueCategory.transmisyon:
        return 'Transmisyon';
      case IssueCategory.diger:
        return 'Diğer';
    }
  }
}

class TirePressure {
  final double frontLeft;
  final double frontRight;
  final double rearLeftOuter;
  final double rearLeftInner;
  final double rearRightOuter;
  final double rearRightInner;
  final double targetPressure;

  const TirePressure({
    required this.frontLeft,
    required this.frontRight,
    required this.rearLeftOuter,
    required this.rearLeftInner,
    required this.rearRightOuter,
    required this.rearRightInner,
    this.targetPressure = 8.5,
  });

  bool isLow(double value) => value < targetPressure * 0.9;
  bool isCritical(double value) => value < targetPressure * 0.8;
}
