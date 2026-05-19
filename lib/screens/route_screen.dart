import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final trip = appState.currentTrip;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sefer & Rota'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rotayı Güncelle',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rota güncellendi'),
                  backgroundColor: AppColors.primaryGreen,
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: trip == null
          ? const _NoTripView()
          : _TripRouteView(trip: trip, appState: appState),
    );
  }
}

class _NoTripView extends StatelessWidget {
  const _NoTripView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_outlined,
            size: 80,
            color: theme.colorScheme.onSurface.withAlpha(60),
          ),
          const SizedBox(height: 16),
          Text('Aktif sefer bulunmuyor', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Yeni bir sefer planı oluşturmak için\ndispatche ulaşın.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TripRouteView extends StatelessWidget {
  final Trip trip;
  final AppState appState;

  const _TripRouteView({required this.trip, required this.appState});

  String _formatEta(DateTime eta) {
    final now = DateTime.now();
    final diff = eta.difference(now);
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return '${h}s ${m}dk sonra';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // ─── Trip Header ──────────────────────────────────────────────────
        _TripHeader(trip: trip),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.standardPadding),
            children: [
              // ─── Map Placeholder ────────────────────────────────────────
              _MapPlaceholder(),
              const SizedBox(height: 16),

              // ─── Route Details Card ─────────────────────────────────────
              const SectionHeader(
                title: 'Rota Detayları',
                leadingIcon: Icons.route,
              ),
              const SizedBox(height: 8),
              _RouteDetailsCard(trip: trip),
              const SizedBox(height: 16),

              // ─── Weather Warning ────────────────────────────────────────
              _WeatherWarningCard(),
              const SizedBox(height: 16),

              // ─── Fuel Stations ──────────────────────────────────────────
              const SectionHeader(
                title: 'Yakıt İstasyonları',
                leadingIcon: Icons.local_gas_station,
              ),
              const SizedBox(height: 8),
              _FuelStationsList(),
              const SizedBox(height: 80), // Space for button
            ],
          ),
        ),

        // ─── Start Route Button ───────────────────────────────────────────
        _StartRouteButton(trip: trip, appState: appState),
      ],
    );
  }
}

class _TripHeader extends StatelessWidget {
  final Trip trip;

  const _TripHeader({required this.trip});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.standardPadding),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          bottom: BorderSide(
            color: theme.dividerTheme.color ?? AppColors.darkDivider,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.destination,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${trip.departureCity} → ${trip.destination}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${trip.remainingDistanceKm.toStringAsFixed(0)} km',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.primaryGreenLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('kalan mesafe', style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        color: theme.cardTheme.color,
        border: Border.all(
          color: theme.dividerTheme.color ?? AppColors.darkDivider,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Grid lines for map feel
          CustomPaint(
            size: const Size(double.infinity, 200),
            painter: _MapGridPainter(
              color: (theme.dividerTheme.color ?? AppColors.darkDivider)
                  .withAlpha(80),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  size: 48,
                  color: AppColors.errorRedLight,
                ),
                const SizedBox(height: 8),
                Text(
                  'Harita Yükleniyor...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(120),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'İstanbul → Hamburg Limanı',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          // Route line indicator
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withAlpha(200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '📍 Mevcut konum aktif',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final Color color;

  _MapGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5;

    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RouteDetailsCard extends StatelessWidget {
  final Trip trip;

  const _RouteDetailsCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final waypoints = [trip.departureCity, ...trip.waypoints, trip.destination];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Column(
          children: List.generate(waypoints.length, (index) {
            final isFirst = index == 0;
            final isLast = index == waypoints.length - 1;
            final isCurrent = index == 1; // Sofia - passed
            return _WaypointItem(
              name: waypoints[index],
              isFirst: isFirst,
              isLast: isLast,
              isPassed: index < 2,
              isCurrent: false,
            );
          }),
        ),
      ),
    );
  }
}

class _WaypointItem extends StatelessWidget {
  final String name;
  final bool isFirst;
  final bool isLast;
  final bool isPassed;
  final bool isCurrent;

  const _WaypointItem({
    required this.name,
    required this.isFirst,
    required this.isLast,
    required this.isPassed,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dotColor = isPassed
        ? AppColors.primaryGreenLight
        : isCurrent
            ? AppColors.accentAmber
            : theme.colorScheme.onSurface.withAlpha(60);

    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                if (!isFirst)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isPassed
                          ? AppColors.primaryGreenLight
                          : theme.dividerTheme.color,
                    ),
                  ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                    border: Border.all(
                      color: dotColor,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isPassed
                          ? AppColors.primaryGreenLight
                          : theme.dividerTheme.color,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            isFirst || isLast ? FontWeight.bold : FontWeight.normal,
                        color: isPassed
                            ? AppColors.primaryGreenLight
                            : null,
                      ),
                    ),
                  ),
                  if (isFirst)
                    const Text(
                      'KALKIŞ',
                      style: TextStyle(
                        color: AppColors.accentAmber,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  if (isLast)
                    const Text(
                      'VARIŞ',
                      style: TextStyle(
                        color: AppColors.primaryGreenLight,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  if (isPassed && !isFirst)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.primaryGreenLight,
                      size: 16,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherWarningCard extends StatelessWidget {
  const _WeatherWarningCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: AppColors.warningYellow.withAlpha(100),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.wb_cloudy,
                  color: AppColors.warningYellow,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hava Durumu Uyarıları',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _WeatherAlert(
              location: 'Bolu Dağı (km 224)',
              condition: 'Yoğun Sis Bekleniyor',
              severity: 'Orta',
              icon: '🌫️',
              color: AppColors.warningYellow,
            ),
            const Divider(height: 16),
            _WeatherAlert(
              location: 'E80 Edirne Girişi',
              condition: 'Kuvvetli Rüzgar (65 km/s)',
              severity: 'Dikkat',
              icon: '💨',
              color: AppColors.infoBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherAlert extends StatelessWidget {
  final String location;
  final String condition;
  final String severity;
  final String icon;
  final Color color;

  const _WeatherAlert({
    required this.location,
    required this.condition,
    required this.severity,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location,
                style: theme.textTheme.bodySmall,
              ),
              Text(
                condition,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withAlpha(30),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withAlpha(80)),
          ),
          child: Text(
            severity,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _FuelStationsList extends StatelessWidget {
  const _FuelStationsList();

  static const List<_FuelStation> stations = [
    _FuelStation(
      name: 'Total Opet - Bolu',
      distance: 12,
      dieselPrice: 45.80,
      adblueAvailable: true,
    ),
    _FuelStation(
      name: 'Shell - Gerede',
      distance: 38,
      dieselPrice: 46.20,
      adblueAvailable: true,
    ),
    _FuelStation(
      name: 'BP - Düzce',
      distance: 67,
      dieselPrice: 45.60,
      adblueAvailable: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: stations.asMap().entries.map((entry) {
          final i = entry.key;
          final station = entry.value;
          return Column(
            children: [
              _FuelStationItem(station: station),
              if (i < stations.length - 1) const Divider(height: 1, indent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _FuelStation {
  final String name;
  final int distance;
  final double dieselPrice;
  final bool adblueAvailable;

  const _FuelStation({
    required this.name,
    required this.distance,
    required this.dieselPrice,
    required this.adblueAvailable,
  });
}

class _FuelStationItem extends StatelessWidget {
  final _FuelStation station;

  const _FuelStationItem({required this.station});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.accentAmber.withAlpha(30),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.local_gas_station,
          color: AppColors.accentAmber,
          size: 22,
        ),
      ),
      title: Text(station.name, style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
      )),
      subtitle: Row(
        children: [
          Text(
            '${station.distance} km ileride',
            style: theme.textTheme.bodySmall,
          ),
          if (station.adblueAvailable) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.infoBlue.withAlpha(30),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'AdBlue',
                style: TextStyle(
                  color: AppColors.infoBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      trailing: Text(
        '₺${station.dieselPrice.toStringAsFixed(2)}',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.primaryGreenLight,
        ),
      ),
    );
  }
}

class _StartRouteButton extends StatelessWidget {
  final Trip trip;
  final AppState appState;

  const _StartRouteButton({required this.trip, required this.appState});

  @override
  Widget build(BuildContext context) {
    final isActive = trip.isActive;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerTheme.color ?? AppColors.darkDivider,
            width: 1,
          ),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          if (!isActive) {
            appState.startTrip();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('🚛 Sefer başlatıldı! İyi yolculuklar.'),
                backgroundColor: AppColors.primaryGreen,
              ),
            );
          }
        },
        icon: Icon(isActive ? Icons.navigation : Icons.play_arrow, size: 26),
        label: Text(
          isActive ? 'ROTA AKTİF - NAVİGASYON' : 'ROTAYI BAŞLAT',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isActive
              ? AppColors.infoBlue
              : AppColors.primaryGreen,
        ),
      ),
    );
  }
}
