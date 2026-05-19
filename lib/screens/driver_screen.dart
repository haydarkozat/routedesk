import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/drive_session.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final session = appState.driveSession;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zaman & Yorgunluk'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _tachographBgColor(session.tachographMode),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _tachographIcon(session.tachographMode),
                  size: 14,
                  color: _tachographTextColor(session.tachographMode),
                ),
                const SizedBox(width: 4),
                Text(
                  session.tachographMode.label,
                  style: TextStyle(
                    color: _tachographTextColor(session.tachographMode),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        children: [
          // ─── Circular Drive Time Gauge ───────────────────────────────────
          _ContinuousDriveGauge(session: session),
          const SizedBox(height: 20),

          // ─── Three Metric Cards ──────────────────────────────────────────
          const SectionHeader(
            title: 'Sürüş Metrikleri',
            leadingIcon: Icons.analytics,
          ),
          const SizedBox(height: 8),
          _DriveMetricsSection(session: session),
          const SizedBox(height: 16),

          // ─── Rest Requirement Card ───────────────────────────────────────
          _RestRequirementCard(session: session),
          const SizedBox(height: 16),

          // ─── Nearby Rest Areas ───────────────────────────────────────────
          const SectionHeader(
            title: 'Yakındaki Dinlenme Alanları',
            leadingIcon: Icons.local_parking,
          ),
          const SizedBox(height: 8),
          _RestAreasList(),
          const SizedBox(height: 20),

          // ─── Break Button ─────────────────────────────────────────────────
          _BreakButton(session: session, appState: appState),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Color _tachographBgColor(TachographMode mode) {
    switch (mode) {
      case TachographMode.suruyor:
        return AppColors.primaryGreen.withAlpha(60);
      case TachographMode.dinleniyor:
        return AppColors.infoBlue.withAlpha(60);
      case TachographMode.bekliyor:
        return AppColors.warningYellow.withAlpha(60);
      case TachographMode.hazirlik:
        return AppColors.accentAmber.withAlpha(60);
    }
  }

  Color _tachographTextColor(TachographMode mode) {
    switch (mode) {
      case TachographMode.suruyor:
        return AppColors.primaryGreenLight;
      case TachographMode.dinleniyor:
        return AppColors.infoBlue;
      case TachographMode.bekliyor:
        return AppColors.warningYellow;
      case TachographMode.hazirlik:
        return AppColors.accentAmber;
    }
  }

  IconData _tachographIcon(TachographMode mode) {
    switch (mode) {
      case TachographMode.suruyor:
        return Icons.directions_car;
      case TachographMode.dinleniyor:
        return Icons.hotel;
      case TachographMode.bekliyor:
        return Icons.pause_circle;
      case TachographMode.hazirlik:
        return Icons.assignment;
    }
  }
}

// ─── Circular Drive Gauge ────────────────────────────────────────────────────

class _ContinuousDriveGauge extends StatelessWidget {
  final DriveSession session;

  const _ContinuousDriveGauge({required this.session});

  Color get _gaugeColor {
    final p = session.continuousDrivePercent;
    if (p >= 0.9) return AppColors.critical;
    if (p >= 0.75) return AppColors.warningYellow;
    return AppColors.primaryGreenLight;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Column(
          children: [
            Text(
              'Sürekli Sürüş Takibi',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              'AB Yönetmeliği: maks 4.5 saat (270 dk)',
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(
                painter: _DriveGaugePainter(
                  progress: session.continuousDrivePercent,
                  color: _gaugeColor,
                  trackColor: _gaugeColor.withAlpha(30),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        session.continuousDriveFormatted,
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: _gaugeColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'sürekli sürüş',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _gaugeColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          session.requiresBreak
                              ? 'MOLA GEREKLİ!'
                              : 'Sonraki mola: ${session.minutesToNextBreakFormatted}',
                          style: TextStyle(
                            color: _gaugeColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriveGaugePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  _DriveGaugePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 16;
    const startAngle = -math.pi * 0.75; // Start at 7 o'clock
    const sweepAngle = math.pi * 1.5; // 270 degrees arc

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    // Draw track
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Draw progress
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }

    // Draw tick marks
    final tickPaint = Paint()
      ..color = color.withAlpha(60)
      ..strokeWidth = 2;

    for (int i = 0; i <= 6; i++) {
      final angle = startAngle + (sweepAngle / 6) * i;
      final innerPoint = Offset(
        center.dx + (radius - 14) * math.cos(angle),
        center.dy + (radius - 14) * math.sin(angle),
      );
      final outerPoint = Offset(
        center.dx + (radius + 4) * math.cos(angle),
        center.dy + (radius + 4) * math.sin(angle),
      );
      canvas.drawLine(innerPoint, outerPoint, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DriveGaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ─── Drive Metrics Section ───────────────────────────────────────────────────

class _DriveMetricsSection extends StatelessWidget {
  final DriveSession session;

  const _DriveMetricsSection({required this.session});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DriveMetricCard(
          label: 'Sürekli Sürüş',
          currentLabel: session.continuousDriveFormatted,
          limitLabel: session.formatMinutes(DriveSession.continuousLimitMinutes),
          remainingLabel: session.minutesToNextBreakFormatted + ' kaldı',
          progress: session.continuousDrivePercent,
          icon: Icons.directions_car,
        ),
        const SizedBox(height: 10),
        _DriveMetricCard(
          label: 'Günlük Sürüş',
          currentLabel: session.dailyDriveFormatted,
          limitLabel: session.formatMinutes(DriveSession.dailyLimitMinutes),
          remainingLabel: session.remainingDailyFormatted + ' kaldı',
          progress: session.dailyDrivePercent,
          icon: Icons.today,
        ),
        const SizedBox(height: 10),
        _DriveMetricCard(
          label: 'Haftalık Sürüş',
          currentLabel: session.weeklyDriveFormatted,
          limitLabel: session.formatMinutes(DriveSession.weeklyLimitMinutes),
          remainingLabel: session.remainingWeeklyFormatted + ' kaldı',
          progress: session.weeklyDrivePercent,
          icon: Icons.date_range,
        ),
      ],
    );
  }
}

class _DriveMetricCard extends StatelessWidget {
  final String label;
  final String currentLabel;
  final String limitLabel;
  final String remainingLabel;
  final double progress;
  final IconData icon;

  const _DriveMetricCard({
    required this.label,
    required this.currentLabel,
    required this.limitLabel,
    required this.remainingLabel,
    required this.progress,
    required this.icon,
  });

  Color get _color {
    if (progress >= 0.9) return AppColors.critical;
    if (progress >= 0.75) return AppColors.warningYellow;
    return AppColors.primaryGreenLight;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _color.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 22, color: _color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.titleSmall),
                      Text(remainingLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _color,
                            fontWeight: FontWeight.bold,
                          )),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currentLabel,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: _color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/ $limitLabel',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: _color.withAlpha(25),
                valueColor: AlwaysStoppedAnimation<Color>(_color),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0', style: theme.textTheme.labelSmall),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: _color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('100%', style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Rest Requirement Card ───────────────────────────────────────────────────

class _RestRequirementCard extends StatelessWidget {
  final DriveSession session;

  const _RestRequirementCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrgent = session.requiresBreak || session.breakWarning;
    final color = session.requiresBreak
        ? AppColors.critical
        : session.breakWarning
            ? AppColors.warningYellow
            : AppColors.primaryGreenLight;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: color.withAlpha(isUrgent ? 150 : 60),
            width: isUrgent ? 1.5 : 1,
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                session.requiresBreak
                    ? Icons.hotel
                    : Icons.timer,
                size: 28,
                color: color,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.requiresBreak
                        ? 'Zorunlu Mola!'
                        : 'Sonraki Zorunlu Mola',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: session.requiresBreak ? color : null,
                    ),
                  ),
                  Text(
                    session.requiresBreak
                        ? 'Hemen 45 dakika dinlenin (AB yönetmeliği)'
                        : 'Yaklaşık ${session.minutesToNextBreakFormatted} sonra',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: isUrgent ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Son dinlenme: ${session.formatMinutes(session.lastRestMinutes)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Nearby Rest Areas ───────────────────────────────────────────────────────

class _RestAreasList extends StatelessWidget {
  const _RestAreasList();

  static const List<_RestArea> restAreas = [
    _RestArea(
      name: 'Bolu TIR Parkı',
      distance: 8,
      rating: 4.2,
      spots: 24,
      hasShower: true,
      hasRestaurant: true,
    ),
    _RestArea(
      name: 'Gerede Dinlenme Tesisi',
      distance: 34,
      rating: 3.8,
      spots: 45,
      hasShower: false,
      hasRestaurant: true,
    ),
    _RestArea(
      name: 'Düzce TIR Parkı',
      distance: 62,
      rating: 4.5,
      spots: 80,
      hasShower: true,
      hasRestaurant: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: restAreas.asMap().entries.map((entry) {
          final i = entry.key;
          final area = entry.value;
          return Column(
            children: [
              _RestAreaItem(area: area),
              if (i < restAreas.length - 1)
                const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _RestArea {
  final String name;
  final int distance;
  final double rating;
  final int spots;
  final bool hasShower;
  final bool hasRestaurant;

  const _RestArea({
    required this.name,
    required this.distance,
    required this.rating,
    required this.spots,
    required this.hasShower,
    required this.hasRestaurant,
  });
}

class _RestAreaItem extends StatelessWidget {
  final _RestArea area;

  const _RestAreaItem({required this.area});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.infoBlue.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_parking,
              color: AppColors.infoBlue,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  area.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 13, color: AppColors.accentAmber),
                    const SizedBox(width: 2),
                    Text(
                      area.rating.toStringAsFixed(1),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.accentAmber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.local_parking,
                      size: 13,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${area.spots} park',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    if (area.hasShower)
                      Text('🚿', style: const TextStyle(fontSize: 12)),
                    if (area.hasRestaurant)
                      Text('🍽️', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${area.distance} km',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreenLight,
                ),
              ),
              const Text(
                'ileride',
                style: TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Break Button ────────────────────────────────────────────────────────────

class _BreakButton extends StatelessWidget {
  final DriveSession session;
  final AppState appState;

  const _BreakButton({required this.session, required this.appState});

  @override
  Widget build(BuildContext context) {
    final isDriving = session.tachographMode == TachographMode.suruyor;
    return ElevatedButton.icon(
      onPressed: () {
        if (isDriving) {
          appState.startBreak();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('☕ Mola başlatıldı. Zorunlu 45 dk dinlenme süreci.'),
              backgroundColor: AppColors.infoBlue,
            ),
          );
        } else {
          appState.endBreak();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🚛 Sürüşe devam edildi.'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        }
      },
      icon: Icon(
        isDriving ? Icons.coffee : Icons.play_arrow,
        size: 26,
      ),
      label: Text(
        isDriving ? 'MOLA BAŞLAT' : 'SÜRÜŞE DEVAM',
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isDriving ? const Color(0xFF6A1B9A) : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
    );
  }
}
