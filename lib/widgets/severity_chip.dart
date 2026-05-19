import 'package:flutter/material.dart';
import '../models/vehicle_issue.dart';
import '../theme/app_theme.dart';

class SeverityChip extends StatelessWidget {
  final IssueSeverity severity;
  final bool compact;

  const SeverityChip({
    super.key,
    required this.severity,
    this.compact = false,
  });

  Color get _bgColor {
    switch (severity) {
      case IssueSeverity.critical:
        return AppColors.critical.withAlpha(30);
      case IssueSeverity.warning:
        return AppColors.warning.withAlpha(30);
      case IssueSeverity.info:
        return AppColors.info.withAlpha(30);
    }
  }

  Color get _borderColor {
    switch (severity) {
      case IssueSeverity.critical:
        return AppColors.critical;
      case IssueSeverity.warning:
        return AppColors.warning;
      case IssueSeverity.info:
        return AppColors.info;
    }
  }

  Color get _textColor {
    switch (severity) {
      case IssueSeverity.critical:
        return AppColors.errorRedLight;
      case IssueSeverity.warning:
        return AppColors.warningYellow;
      case IssueSeverity.info:
        return AppColors.infoBlue;
    }
  }

  String get _label {
    switch (severity) {
      case IssueSeverity.critical:
        return 'Kritik';
      case IssueSeverity.warning:
        return 'Önemli';
      case IssueSeverity.info:
        return 'Bilgi';
    }
  }

  String get _emoji {
    switch (severity) {
      case IssueSeverity.critical:
        return '🔴';
      case IssueSeverity.warning:
        return '🟡';
      case IssueSeverity.info:
        return '🔵';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _emoji,
            style: TextStyle(fontSize: compact ? 10 : 12),
          ),
          const SizedBox(width: 4),
          Text(
            _label,
            style: TextStyle(
              color: _textColor,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentStatusChip extends StatelessWidget {
  final String status;
  final String label;

  const DocumentStatusChip({
    super.key,
    required this.status,
    required this.label,
  });

  Color get _bgColor {
    switch (status) {
      case 'onaylandi':
        return AppColors.successGreen.withAlpha(30);
      case 'bekliyor':
        return AppColors.warning.withAlpha(30);
      case 'hata':
        return AppColors.critical.withAlpha(30);
      case 'yukleniyor':
        return AppColors.info.withAlpha(30);
      default:
        return Colors.grey.withAlpha(30);
    }
  }

  Color get _textColor {
    switch (status) {
      case 'onaylandi':
        return const Color(0xFF43A047);
      case 'bekliyor':
        return AppColors.warningYellow;
      case 'hata':
        return AppColors.errorRedLight;
      case 'yukleniyor':
        return AppColors.infoBlue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _textColor.withAlpha(80), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
