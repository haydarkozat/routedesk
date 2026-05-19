import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/document.dart';
import '../theme/app_theme.dart';
import '../widgets/severity_chip.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evrak & Yük Takibi'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Aktif'),
                  const SizedBox(width: 6),
                  if (appState.activeDocuments.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accentAmber,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${appState.activeDocuments.length}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Tab(text: 'Tamamlanan'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _DocumentList(
                  documents: appState.activeDocuments,
                  emptyMessage: 'Aktif evrak bulunmuyor',
                  onTap: (doc) => _showDocumentBottomSheet(context, doc, appState),
                ),
                _DocumentList(
                  documents: appState.completedDocuments,
                  emptyMessage: 'Tamamlanan evrak yok',
                  onTap: (doc) => _showDocumentBottomSheet(context, doc, appState),
                ),
              ],
            ),
          ),

          // ─── Teslimat Tamamla Button ──────────────────────────────────────
          if (appState.currentTrip?.isActive == true)
            _CompleteDeliveryButton(appState: appState),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScanDocument(context),
        icon: const Icon(Icons.camera_alt),
        label: const Text(
          'BELGE TARA',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showDocumentBottomSheet(
      BuildContext context, Document doc, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DocumentDetailSheet(doc: doc, appState: appState),
    );
  }

  void _showScanDocument(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ScanDocumentSheet(),
    );
  }
}

class _DocumentList extends StatelessWidget {
  final List<Document> documents;
  final String emptyMessage;
  final void Function(Document) onTap;

  const _DocumentList({
    required this.documents,
    required this.emptyMessage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (documents.isEmpty) {
      final theme = Theme.of(context);
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_open,
              size: 64,
              color: theme.colorScheme.onSurface.withAlpha(60),
            ),
            const SizedBox(height: 12),
            Text(emptyMessage, style: theme.textTheme.bodyLarge),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppTheme.standardPadding),
      itemCount: documents.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final doc = documents[index];
        return _DocumentCard(document: doc, onTap: () => onTap(doc));
      },
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final Document document;
  final VoidCallback onTap;

  const _DocumentCard({required this.document, required this.onTap});

  IconData get _typeIcon {
    switch (document.type) {
      case DocumentType.irsaliye:
        return Icons.receipt_long;
      case DocumentType.gumruk:
        return Icons.account_balance;
      case DocumentType.cmr:
        return Icons.assignment;
      case DocumentType.fatura:
        return Icons.request_quote;
      case DocumentType.sigorta:
        return Icons.security;
      case DocumentType.diger:
        return Icons.description;
    }
  }

  Color get _typeColor {
    switch (document.type) {
      case DocumentType.irsaliye:
        return AppColors.infoBlue;
      case DocumentType.gumruk:
        return const Color(0xFF6A1B9A);
      case DocumentType.cmr:
        return AppColors.accentAmber;
      case DocumentType.fatura:
        return AppColors.primaryGreenLight;
      case DocumentType.sigorta:
        return const Color(0xFF00695C);
      case DocumentType.diger:
        return Colors.grey;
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
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.standardPadding),
          child: Row(
            children: [
              // Type Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _typeColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_typeIcon, color: _typeColor, size: 26),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.typeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _typeColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      document.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (document.notes != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        document.notes!,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Status + Time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  DocumentStatusChip(
                    status: document.status.name,
                    label: document.statusLabel,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(document.timestamp),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),

              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentDetailSheet extends StatelessWidget {
  final Document doc;
  final AppState appState;

  const _DocumentDetailSheet({required this.doc, required this.appState});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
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
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.typeLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.accentAmber,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            doc.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                    DocumentStatusChip(
                      status: doc.status.name,
                      label: doc.statusLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (doc.notes != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCardElevated
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(doc.notes!, style: theme.textTheme.bodyMedium),
                  ),
                  const SizedBox(height: 16),
                ],

                // Detail rows
                _DetailRow(label: 'Belge ID', value: doc.id),
                _DetailRow(
                  label: 'Tarih',
                  value: _formatDateTime(doc.timestamp),
                ),
                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('📷 Fotoğraf ekleme açıldı...'),
                              backgroundColor: AppColors.infoBlue,
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_a_photo, size: 20),
                        label: const Text('FOTOĞRAF EKLE'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          side: const BorderSide(
                              color: AppColors.infoBlue, width: 2),
                          foregroundColor: AppColors.infoBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          appState.updateDocumentStatus(
                              doc.id, DocumentStatus.onaylandi);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ E-İmza tamamlandı!'),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        },
                        icon: const Icon(Icons.draw, size: 20),
                        label: const Text('E-İMZA'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label:',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _ScanDocumentSheet extends StatelessWidget {
  const _ScanDocumentSheet();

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
                Text('Belge Tara', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'Taramak istediğiniz belge türünü seçin',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                _ScanOption(
                  icon: Icons.receipt_long,
                  label: 'İrsaliye Tara',
                  color: AppColors.infoBlue,
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 10),
                _ScanOption(
                  icon: Icons.account_balance,
                  label: 'Gümrük Belgesi',
                  color: const Color(0xFF6A1B9A),
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 10),
                _ScanOption(
                  icon: Icons.assignment,
                  label: 'CMR Konşimento',
                  color: AppColors.accentAmber,
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 10),
                _ScanOption(
                  icon: Icons.description,
                  label: 'Diğer Belge',
                  color: Colors.grey,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ScanOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: color.withAlpha(20),
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 14),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(Icons.camera_alt, color: color.withAlpha(150), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompleteDeliveryButton extends StatelessWidget {
  final AppState appState;

  const _CompleteDeliveryButton({required this.appState});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          top: BorderSide(
            color: theme.dividerTheme.color ?? AppColors.darkDivider,
            width: 1,
          ),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () => _confirmDelivery(context),
        icon: const Icon(Icons.check_circle, size: 26),
        label: const Text(
          'TESLİMAT TAMAMLA',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreenLight,
        ),
      ),
    );
  }

  void _confirmDelivery(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        title: const Text('Teslimatı Tamamla'),
        content: const Text(
          'Tüm evraklar tamamlanmış mı? Teslimatı onaylamak istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              appState.completeDelivery();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Teslimat başarıyla tamamlandı!'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
            ),
            child: const Text('Tamamla'),
          ),
        ],
      ),
    );
  }
}
