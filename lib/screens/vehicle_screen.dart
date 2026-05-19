import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/vehicle_issue.dart';
import '../theme/app_theme.dart';
import '../widgets/severity_chip.dart';
import '../widgets/section_header.dart';

class VehicleScreen extends StatelessWidget {
  const VehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Araç Sağlığı'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: appState.criticalIssueCount > 0
                  ? AppColors.critical.withAlpha(40)
                  : AppColors.primaryGreen.withAlpha(40),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: appState.criticalIssueCount > 0
                    ? AppColors.critical
                    : AppColors.primaryGreenLight,
                width: 1,
              ),
            ),
            child: Text(
              appState.criticalIssueCount > 0
                  ? '${appState.criticalIssueCount} Kritik Arıza'
                  : 'Sistem Normal',
              style: TextStyle(
                color: appState.criticalIssueCount > 0
                    ? AppColors.errorRedLight
                    : AppColors.primaryGreenLight,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        children: [
          // ─── Vehicle Info Header ────────────────────────────────────────
          _VehicleInfoHeader(),
          const SizedBox(height: 16),

          // ─── Severity Summary ───────────────────────────────────────────
          _SeveritySummaryRow(appState: appState),
          const SizedBox(height: 16),

          // ─── TPMS Card ──────────────────────────────────────────────────
          const SectionHeader(
            title: 'Lastik Basınç Sistemi (TPMS)',
            leadingIcon: Icons.tire_repair,
          ),
          const SizedBox(height: 8),
          _TpmsCard(),
          const SizedBox(height: 16),

          // ─── Current Issues ─────────────────────────────────────────────
          SectionHeader(
            title: 'Aktif Arızalar (${appState.vehicleIssues.length})',
            leadingIcon: Icons.warning_amber,
            iconColor: AppColors.warningYellow,
          ),
          const SizedBox(height: 8),
          if (appState.vehicleIssues.isEmpty)
            _NoIssuesCard()
          else
            _IssuesList(issues: appState.vehicleIssues, appState: appState),
          const SizedBox(height: 16),

          // ─── Fuel Efficiency ────────────────────────────────────────────
          const SectionHeader(
            title: 'Yakıt Verimliliği',
            leadingIcon: Icons.local_gas_station,
          ),
          const SizedBox(height: 8),
          _FuelEfficiencyCard(score: appState.driveSession.driveScore),
          const SizedBox(height: 20),

          // ─── Report Issue Button ─────────────────────────────────────────
          ElevatedButton.icon(
            onPressed: () => _showReportIssueSheet(context, appState),
            icon: const Icon(Icons.report_problem, size: 24),
            label: const Text(
              'ARIZA BİLDİR',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentAmber,
              foregroundColor: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showReportIssueSheet(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: _ReportIssueSheet(appState: appState),
      ),
    );
  }
}

class _VehicleInfoHeader extends StatelessWidget {
  const _VehicleInfoHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withAlpha(30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.local_shipping,
                size: 36,
                color: AppColors.primaryGreenLight,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '34 TIR 4521',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Mercedes-Benz Actros 1851 LS',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.build_circle,
                        size: 14,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Son bakım: 15.04.2024 (12.500 km önce)',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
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

class _SeveritySummaryRow extends StatelessWidget {
  final AppState appState;

  const _SeveritySummaryRow({required this.appState});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SeverityCounter(
            count: appState.criticalIssueCount,
            label: 'Kritik',
            color: AppColors.critical,
            emoji: '🔴',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SeverityCounter(
            count: appState.warningIssueCount,
            label: 'Önemli',
            color: AppColors.warningYellow,
            emoji: '🟡',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SeverityCounter(
            count: appState.infoIssueCount,
            label: 'Bilgi',
            color: AppColors.infoBlue,
            emoji: '🔵',
          ),
        ),
      ],
    );
  }
}

class _SeverityCounter extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final String emoji;

  const _SeverityCounter({
    required this.count,
    required this.label,
    required this.color,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: count > 0
              ? Border.all(color: color.withAlpha(100), width: 1)
              : null,
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: count > 0 ? color : theme.colorScheme.onSurface.withAlpha(60),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TpmsCard extends StatelessWidget {
  const _TpmsCard();

  static const tireData = [
    _TireData(position: 'Ön Sol', value: 8.4, row: 0, col: 0),
    _TireData(position: 'Ön Sağ', value: 8.6, row: 0, col: 1),
    _TireData(position: 'Arka Sol D.', value: 7.8, row: 1, col: 0),
    _TireData(position: 'Arka Sol İç', value: 8.5, row: 1, col: 1),
    _TireData(position: 'Arka Sağ İç', value: 8.7, row: 2, col: 0),
    _TireData(position: 'Arka Sağ D.', value: 8.3, row: 2, col: 1),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.standardPadding),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Hedef: 8.5 bar',
                  style: theme.textTheme.bodySmall,
                ),
                Row(
                  children: [
                    _TireLegend(color: AppColors.critical, label: '<6.8 bar'),
                    const SizedBox(width: 8),
                    _TireLegend(color: AppColors.warningYellow, label: '<7.65 bar'),
                    const SizedBox(width: 8),
                    _TireLegend(
                        color: AppColors.primaryGreenLight, label: 'Normal'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.5,
              children: tireData
                  .map((t) => _TireCard(tire: t))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TireLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _TireLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _TireData {
  final String position;
  final double value;
  final int row;
  final int col;

  const _TireData({
    required this.position,
    required this.value,
    required this.row,
    required this.col,
  });

  Color get color {
    if (value < 6.8) return AppColors.critical;
    if (value < 7.65) return AppColors.warningYellow;
    return AppColors.primaryGreenLight;
  }

  bool get isLow => value < 7.65;
}

class _TireCard extends StatelessWidget {
  final _TireData tire;

  const _TireCard({required this.tire});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tire.color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: tire.color.withAlpha(tire.isLow ? 150 : 60),
          width: tire.isLow ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 10, color: tire.color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tire.position,
                  style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${tire.value} bar',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tire.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          if (tire.isLow)
            Icon(Icons.warning_amber, size: 16, color: tire.color),
        ],
      ),
    );
  }
}

class _IssuesList extends StatelessWidget {
  final List<VehicleIssue> issues;
  final AppState appState;

  const _IssuesList({required this.issues, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: issues.asMap().entries.map((entry) {
          final i = entry.key;
          final issue = entry.value;
          return Column(
            children: [
              _IssueItem(issue: issue, appState: appState),
              if (i < issues.length - 1)
                const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _IssueItem extends StatelessWidget {
  final VehicleIssue issue;
  final AppState appState;

  const _IssueItem({required this.issue, required this.appState});

  Color get _severityColor {
    switch (issue.severity) {
      case IssueSeverity.critical:
        return AppColors.critical;
      case IssueSeverity.warning:
        return AppColors.warningYellow;
      case IssueSeverity.info:
        return AppColors.infoBlue;
    }
  }

  IconData get _categoryIcon {
    switch (issue.category) {
      case IssueCategory.motor:
        return Icons.settings;
      case IssueCategory.fren:
        return Icons.stop_circle;
      case IssueCategory.lastik:
        return Icons.tire_repair;
      case IssueCategory.elektrik:
        return Icons.electric_bolt;
      case IssueCategory.yakit:
        return Icons.local_gas_station;
      case IssueCategory.sogutma:
        return Icons.ac_unit;
      case IssueCategory.transmisyon:
        return Icons.settings_input_composite;
      case IssueCategory.diger:
        return Icons.build;
    }
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays > 0) return '${diff.inDays} gün önce';
    if (diff.inHours > 0) return '${diff.inHours} saat önce';
    return '${diff.inMinutes} dk önce';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppTheme.standardPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _severityColor.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_categoryIcon, color: _severityColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      issue.categoryLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SeverityChip(severity: issue.severity, compact: true),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  issue.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(issue.timestamp),
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              appState.resolveIssue(issue.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('✅ ${issue.categoryLabel} arızası çözüldü'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryGreenLight,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
            ),
            child: const Text('Çözüldü', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _NoIssuesCard extends StatelessWidget {
  const _NoIssuesCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle,
              size: 48,
              color: AppColors.primaryGreenLight,
            ),
            const SizedBox(height: 8),
            Text(
              'Aktif arıza bulunmuyor',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              'Araç sağlık durumu normal',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _FuelEfficiencyCard extends StatelessWidget {
  final int score;

  const _FuelEfficiencyCard({required this.score});

  Color get _scoreColor {
    if (score >= 80) return AppColors.primaryGreenLight;
    if (score >= 60) return AppColors.warningYellow;
    return AppColors.critical;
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
                Expanded(
                  child: _FuelStat(
                    label: 'Anlık Tüketim',
                    value: '28.4 L/100km',
                    icon: Icons.speed,
                    color: AppColors.infoBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FuelStat(
                    label: 'Ortalama Tüketim',
                    value: '31.2 L/100km',
                    icon: Icons.show_chart,
                    color: AppColors.accentAmber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Sürücü Skoru',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            '$score/100',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: _scoreColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: score / 100,
                          backgroundColor: _scoreColor.withAlpha(30),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_scoreColor),
                          minHeight: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        score >= 80
                            ? 'Mükemmel sürüş performansı!'
                            : score >= 60
                                ? 'İyi performans, gelişim var'
                                : 'Sürüş alışkanlıklarını gözden geçirin',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _scoreColor,
                        ),
                      ),
                    ],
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

class _FuelStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _FuelStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _ReportIssueSheet extends StatefulWidget {
  final AppState appState;

  const _ReportIssueSheet({required this.appState});

  @override
  State<_ReportIssueSheet> createState() => _ReportIssueSheetState();
}

class _ReportIssueSheetState extends State<_ReportIssueSheet> {
  IssueCategory _selectedCategory = IssueCategory.motor;
  IssueSeverity _selectedSeverity = IssueSeverity.warning;
  final TextEditingController _descController = TextEditingController();

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerTheme.color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Arıza Bildir', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 20),

                  // Category Picker
                  Text('Arıza Kategorisi', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  _CategoryPicker(
                    selected: _selectedCategory,
                    onChanged: (cat) => setState(() => _selectedCategory = cat),
                  ),
                  const SizedBox(height: 16),

                  // Severity Picker
                  Text('Önem Derecesi', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  _SeverityPicker(
                    selected: _selectedSeverity,
                    onChanged: (sev) =>
                        setState(() => _selectedSeverity = sev),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text('Açıklama', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Arızayı ayrıntılı olarak açıklayın...',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Submit
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_descController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Lütfen bir açıklama girin'),
                            backgroundColor: AppColors.warningYellow,
                          ),
                        );
                        return;
                      }
                      widget.appState.addVehicleIssue(
                        category: _selectedCategory,
                        severity: _selectedSeverity,
                        description: _descController.text.trim(),
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✅ Arıza bildirildi'),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    },
                    icon: const Icon(Icons.send, size: 22),
                    label: const Text(
                      'ARIZA BİLDİR',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentAmber,
                      foregroundColor: Colors.black,
                    ),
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

class _CategoryPicker extends StatelessWidget {
  final IssueCategory selected;
  final void Function(IssueCategory) onChanged;

  const _CategoryPicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final categories = IssueCategory.values;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((cat) {
        final isSelected = cat == selected;
        return FilterChip(
          label: Text(cat.label),
          selected: isSelected,
          onSelected: (_) => onChanged(cat),
          selectedColor: AppColors.primaryGreen.withAlpha(60),
          checkmarkColor: AppColors.primaryGreenLight,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.primaryGreenLight : null,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }
}

class _SeverityPicker extends StatelessWidget {
  final IssueSeverity selected;
  final void Function(IssueSeverity) onChanged;

  const _SeverityPicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: IssueSeverity.values.map((sev) {
        final isSelected = sev == selected;
        Color color;
        String label;
        switch (sev) {
          case IssueSeverity.critical:
            color = AppColors.critical;
            label = '🔴 Kritik';
            break;
          case IssueSeverity.warning:
            color = AppColors.warningYellow;
            label = '🟡 Önemli';
            break;
          case IssueSeverity.info:
            color = AppColors.infoBlue;
            label = '🔵 Bilgi';
            break;
        }
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: () => onChanged(sev),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color.withAlpha(40) : null,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? color : color.withAlpha(60),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? color : null,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

extension on IssueCategory {
  String get label {
    switch (this) {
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
