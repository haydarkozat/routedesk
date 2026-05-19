import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/drive_session.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'route_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Color _driveTimeColor(int remaining) {
    if (remaining <= 15) return AppColors.critical;
    if (remaining <= 45) return AppColors.warningYellow;
    return AppColors.primaryGreenLight;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final trip = appState.currentTrip;
    final session = appState.driveSession;
    final theme = Theme.of(context);
    final isDark = appState.isDarkMode;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ─── Top Status Bar ─────────────────────────────────────────────
            _TopStatusBar(
              plateNumber: trip?.plateNumber ?? '34 TIR 4521',
              session: session,
              driveTimeColor: _driveTimeColor(session.minutesToNextBreak),
              isDark: isDark,
              onToggleTheme: appState.toggleDarkMode,
            ),

            // ─── Warning Banner ─────────────────────────────────────────────
            if (session.breakWarning)
              _BreakWarningBanner(minutesLeft: session.minutesToNextBreak),
            if (session.requiresBreak)
              _RequiresBreakBanner(),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.standardPadding),
                children: [
                  // ─── Hero Trip Card ───────────────────────────────────────
                  if (trip != null) _HeroTripCard(trip: trip, session: session),
                  const SizedBox(height: 16),

                  // ─── Action Grid ──────────────────────────────────────────
                  const SectionHeader(
                    title: 'Hızlı İşlemler',
                    leadingIcon: Icons.grid_view,
                  ),
                  const SizedBox(height: 8),
                  _ActionGrid(trip: trip, appState: appState),
                  const SizedBox(height: 16),

                  // ─── Stats Row ────────────────────────────────────────────
                  const SectionHeader(
                    title: 'Anlık Durum',
                    leadingIcon: Icons.bar_chart,
                  ),
                  const SizedBox(height: 8),
                  _StatsRow(session: session),
                  const SizedBox(height: 16),

                  // ─── Critical Issues Banner ───────────────────────────────
                  if (appState.criticalIssueCount > 0)
                    _CriticalIssueBanner(count: appState.criticalIssueCount),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Top Status Bar ─────────────────────────────────────────────────────────

class _TopStatusBar extends StatelessWidget {
  final String plateNumber;
  final DriveSession session;
  final Color driveTimeColor;
  final bool isDark;
  final VoidCallback onToggleTheme;

  const _TopStatusBar({
    required this.plateNumber,
    required this.session,
    required this.driveTimeColor,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.primaryGreen,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkDivider : AppColors.primaryGreenDark,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Logo / App Name
          Text(
            'RouteDesk',
            style: theme.textTheme.titleLarge?.copyWith(
              color: isDark ? AppColors.primaryGreenLight : Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(width: 12),

          // Plate Number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCardElevated
                  : Colors.white.withAlpha(40),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDark ? AppColors.darkDivider : Colors.white54,
                width: 1,
              ),
            ),
            child: Text(
              plateNumber,
              style: TextStyle(
                color: isDark ? AppColors.darkTextPrimary : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),

          const Spacer(),

          // Drive Time Chip
          _DriveTimeChip(session: session, color: driveTimeColor, isDark: isDark),

          const SizedBox(width: 8),

          // Theme Toggle
          GestureDetector(
            onTap: onToggleTheme,
            child: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppColors.darkTextSecondary : Colors.white70,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _DriveTimeChip extends StatelessWidget {
  final DriveSession session;
  final Color color;
  final bool isDark;

  const _DriveTimeChip({
    required this.session,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 40 : 30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            session.minutesToNextBreakFormatted,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Warning Banners ────────────────────────────────────────────────────────

class _BreakWarningBanner extends StatelessWidget {
  final int minutesLeft;

  const _BreakWarningBanner({required this.minutesLeft});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.warningYellow.withAlpha(40),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.warningYellow, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '⚠️  $minutesLeft dakika sonra zorunlu mola! Uygun dinlenme alanı arayın.',
              style: const TextStyle(
                color: AppColors.warningYellow,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequiresBreakBanner extends StatelessWidget {
  const _RequiresBreakBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.critical.withAlpha(40),
      child: const Row(
        children: [
          Icon(Icons.error, color: AppColors.errorRedLight, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '🔴  Zorunlu mola süresi doldu! Hemen durunuz.',
              style: TextStyle(
                color: AppColors.errorRedLight,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hero Trip Card ─────────────────────────────────────────────────────────

class _HeroTripCard extends StatelessWidget {
  final dynamic trip;
  final DriveSession session;

  const _HeroTripCard({required this.trip, required this.session});

  String _formatEta(DateTime eta) {
    final now = DateTime.now();
    final diff = eta.difference(now);
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (h > 0) return '${h}s ${m}dk';
    return '${m}dk';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryGreen,
              AppColors.primaryGreenLight,
            ],
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_shipping, color: Colors.white70, size: 18),
                const SizedBox(width: 6),
                Text(
                  'Aktif Sefer  •  ${trip.id}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trip.statusLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              trip.destination,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${trip.departureCity} → ${trip.destination}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _TripStat(
                  icon: Icons.access_time,
                  label: 'ETA',
                  value: _formatEta(trip.eta),
                ),
                const SizedBox(width: 24),
                _TripStat(
                  icon: Icons.route,
                  label: 'Kalan Mesafe',
                  value: '${trip.remainingDistanceKm.toStringAsFixed(0)} km',
                ),
                const SizedBox(width: 24),
                _TripStat(
                  icon: Icons.inventory_2,
                  label: 'Kargo',
                  value: '${trip.cargoWeightTons}t',
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sefer İlerlemesi',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      '${(trip.progressPercent * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: trip.progressPercent,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TripStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _TripStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.white60),
            const SizedBox(width: 3),
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ─── Action Grid ─────────────────────────────────────────────────────────────

class _ActionGrid extends StatelessWidget {
  final dynamic trip;
  final AppState appState;

  const _ActionGrid({required this.trip, required this.appState});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _ActionButton(
          label: 'ROTAYA GİT',
          icon: Icons.navigation,
          color: const Color(0xFF1565C0),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RouteScreen()),
          ),
        ),
        _ActionButton(
          label: 'EVRAKLAR',
          icon: Icons.description,
          color: AppColors.accentAmber,
          onTap: () => _navigateTo(context, 2),
        ),
        _ActionButton(
          label: 'ARAÇ DURUM',
          icon: Icons.build,
          color: AppColors.primaryGreenLight,
          onTap: () => _navigateTo(context, 3),
        ),
        _ActionButton(
          label: 'MOLA',
          icon: Icons.coffee,
          color: const Color(0xFF6A1B9A),
          onTap: () {
            if (appState.driveSession.tachographMode.name == 'suruyor') {
              appState.startBreak();
              _showBreakStarted(context);
            } else {
              appState.endBreak();
              _showBreakEnded(context);
            }
          },
        ),
      ],
    );
  }

  void _navigateTo(BuildContext context, int index) {
    if (index == 1) {
      // Show route screen as full-screen modal
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const RouteScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Alt menüden ilgili sekmeye geçin'),
          backgroundColor: AppColors.primaryGreen,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _showBreakStarted(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Mola başlatıldı. İyi dinlenmeler!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  void _showBreakEnded(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚛 Sürüşe devam ediliyor.'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stats Row ───────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final DriveSession session;

  const _StatsRow({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Sürücü Skoru',
            value: '${session.driveScore}/100',
            icon: Icons.star,
            color: session.driveScore >= 80
                ? AppColors.primaryGreenLight
                : session.driveScore >= 60
                    ? AppColors.warningYellow
                    : AppColors.critical,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Yakıt Menzili',
            value: '340 km',
            icon: Icons.local_gas_station,
            color: AppColors.infoBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Takoğraf',
            value: session.tachographMode.label,
            icon: Icons.speed,
            color: session.tachographMode.name == 'suruyor'
                ? AppColors.primaryGreenLight
                : AppColors.warningYellow,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Critical Issues Banner ──────────────────────────────────────────────────

class _CriticalIssueBanner extends StatelessWidget {
  final int count;

  const _CriticalIssueBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.standardPadding),
      decoration: BoxDecoration(
        color: AppColors.critical.withAlpha(25),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppColors.critical, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: AppColors.errorRedLight, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count kritik araç arızası mevcut!',
                  style: const TextStyle(
                    color: AppColors.errorRedLight,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Araç Durumu ekranını kontrol edin',
                  style: TextStyle(
                    color: AppColors.errorRedLight,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.errorRedLight),
        ],
      ),
    );
  }
}
