import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../models/document.dart';
import '../models/vehicle_issue.dart';
import '../models/drive_session.dart';

class AppState extends ChangeNotifier {
  bool _isDarkMode = true;
  Trip? _currentTrip;
  late DriveSession _driveSession;
  List<Document> _documents = [];
  List<VehicleIssue> _vehicleIssues = [];
  Timer? _driveTimer;
  int _unreadMessages = 3;

  AppState() {
    _initMockData();
    _startDriveTimer();
  }

  // ─── Getters ───────────────────────────────────────────────────────────────

  bool get isDarkMode => _isDarkMode;
  Trip? get currentTrip => _currentTrip;
  DriveSession get driveSession => _driveSession;
  List<Document> get documents => List.unmodifiable(_documents);
  List<Document> get activeDocuments =>
      _documents.where((d) => !d.isCompleted).toList();
  List<Document> get completedDocuments =>
      _documents.where((d) => d.isCompleted).toList();
  List<VehicleIssue> get vehicleIssues =>
      _vehicleIssues.where((i) => !i.isResolved).toList();
  int get criticalIssueCount =>
      vehicleIssues.where((i) => i.severity == IssueSeverity.critical).length;
  int get warningIssueCount =>
      vehicleIssues.where((i) => i.severity == IssueSeverity.warning).length;
  int get infoIssueCount =>
      vehicleIssues.where((i) => i.severity == IssueSeverity.info).length;
  int get unreadMessages => _unreadMessages;

  // ─── Mock Data Init ────────────────────────────────────────────────────────

  void _initMockData() {
    _currentTrip = Trip(
      id: 'SEFER-2024-001',
      destination: 'Hamburg Limanı',
      departureCity: 'İstanbul',
      eta: DateTime.now().add(const Duration(hours: 18, minutes: 30)),
      distanceKm: 2187,
      remainingDistanceKm: 1423,
      status: TripStatus.active,
      driverName: 'Mehmet Yılmaz',
      plateNumber: '34 TIR 4521',
      cargoType: 'Tekstil / Konteyner',
      cargoWeightTons: 24.5,
      waypoints: ['Edirne Sınır Kapısı', 'Sofia', 'Belgrad', 'Viyana'],
    );

    _driveSession = const DriveSession(
      continuousDriveMinutes: 198,
      dailyDriveMinutes: 312,
      weeklyDriveMinutes: 1840,
      remainingDailyMinutes: 228,
      remainingWeeklyMinutes: 1520,
      lastRestMinutes: 45,
      driveScore: 87,
      tachographMode: TachographMode.suruyor,
    );

    _documents = [
      Document(
        id: 'DOC-001',
        type: DocumentType.irsaliye,
        title: 'İrsaliye #INV-2024-8821',
        status: DocumentStatus.onaylandi,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        notes: 'Gönderici: Arçelik A.Ş.',
      ),
      Document(
        id: 'DOC-002',
        type: DocumentType.cmr,
        title: 'CMR Konşimento',
        status: DocumentStatus.bekliyor,
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        notes: 'Alıcı imzası bekleniyor',
      ),
      Document(
        id: 'DOC-003',
        type: DocumentType.gumruk,
        title: 'Gümrük Beyannamesi TR-DE',
        status: DocumentStatus.bekliyor,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        notes: 'Edirne Kapısı için hazır',
      ),
      Document(
        id: 'DOC-004',
        type: DocumentType.sigorta,
        title: 'Kargo Sigortası Poliçesi',
        status: DocumentStatus.onaylandi,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        notes: 'Geçerlilik: 30 gün',
      ),
      Document(
        id: 'DOC-005',
        type: DocumentType.fatura,
        title: 'Nakliye Faturası #2024-441',
        status: DocumentStatus.onaylandi,
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        isCompleted: true,
      ),
    ];

    _vehicleIssues = [
      VehicleIssue(
        id: 'ISS-001',
        category: IssueCategory.lastik,
        severity: IssueSeverity.warning,
        description: 'Sol arka dış lastik basıncı düşük (7.8 bar)',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      VehicleIssue(
        id: 'ISS-002',
        category: IssueCategory.motor,
        severity: IssueSeverity.info,
        description: 'Motor yağı değişim yaklaşıyor (500 km kaldı)',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
      ),
      VehicleIssue(
        id: 'ISS-003',
        category: IssueCategory.sogutma,
        severity: IssueSeverity.info,
        description: 'Soğutma sıvısı seviyesi kontrol edilmeli',
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      ),
    ];
  }

  // ─── Drive Timer ───────────────────────────────────────────────────────────

  void _startDriveTimer() {
    _driveTimer?.cancel();
    if (_currentTrip?.isActive == true &&
        _driveSession.tachographMode == TachographMode.suruyor) {
      _driveTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        _incrementDriveTime();
      });
    }
  }

  void _incrementDriveTime() {
    if (_driveSession.tachographMode != TachographMode.suruyor) return;

    final newContinuous = _driveSession.continuousDriveMinutes + 1;
    final newDaily = _driveSession.dailyDriveMinutes + 1;
    final newWeekly = _driveSession.weeklyDriveMinutes + 1;

    _driveSession = _driveSession.copyWith(
      continuousDriveMinutes: newContinuous.clamp(0, DriveSession.continuousLimitMinutes),
      dailyDriveMinutes: newDaily.clamp(0, DriveSession.dailyLimitMinutes),
      weeklyDriveMinutes: newWeekly.clamp(0, DriveSession.weeklyLimitMinutes),
      remainingDailyMinutes:
          (DriveSession.dailyLimitMinutes - newDaily).clamp(0, DriveSession.dailyLimitMinutes),
      remainingWeeklyMinutes:
          (DriveSession.weeklyLimitMinutes - newWeekly).clamp(0, DriveSession.weeklyLimitMinutes),
    );
    notifyListeners();
  }

  // ─── Actions ───────────────────────────────────────────────────────────────

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void startTrip() {
    if (_currentTrip != null) {
      _currentTrip = _currentTrip!.copyWith(status: TripStatus.active);
      _driveSession = _driveSession.copyWith(
        tachographMode: TachographMode.suruyor,
      );
      _startDriveTimer();
      notifyListeners();
    }
  }

  void startBreak() {
    _driveSession = _driveSession.copyWith(
      tachographMode: TachographMode.dinleniyor,
    );
    _driveTimer?.cancel();
    notifyListeners();
  }

  void endBreak() {
    _driveSession = _driveSession.copyWith(
      continuousDriveMinutes: 0,
      tachographMode: TachographMode.suruyor,
    );
    _startDriveTimer();
    notifyListeners();
  }

  void completeDelivery() {
    if (_currentTrip != null) {
      _currentTrip = _currentTrip!.copyWith(status: TripStatus.completed);
      _driveSession = _driveSession.copyWith(
        tachographMode: TachographMode.bekliyor,
      );
      _driveTimer?.cancel();
      // Tüm belgeleri tamamlandı olarak işaretle
      _documents = _documents
          .map((d) => d.copyWith(
                status: DocumentStatus.onaylandi,
                isCompleted: true,
              ))
          .toList();
      notifyListeners();
    }
  }

  void addVehicleIssue({
    required IssueCategory category,
    required IssueSeverity severity,
    required String description,
  }) {
    final issue = VehicleIssue(
      id: 'ISS-${DateTime.now().millisecondsSinceEpoch}',
      category: category,
      severity: severity,
      description: description,
      timestamp: DateTime.now(),
    );
    _vehicleIssues.insert(0, issue);
    notifyListeners();
  }

  void resolveIssue(String issueId) {
    final idx = _vehicleIssues.indexWhere((i) => i.id == issueId);
    if (idx != -1) {
      _vehicleIssues[idx] = _vehicleIssues[idx].copyWith(isResolved: true);
      notifyListeners();
    }
  }

  void updateDocumentStatus(String docId, DocumentStatus status) {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx != -1) {
      _documents[idx] = _documents[idx].copyWith(status: status);
      notifyListeners();
    }
  }

  void markMessagesRead() {
    _unreadMessages = 0;
    notifyListeners();
  }

  void sendMessage(String text) {
    // Mock: mesaj gönderildi
    notifyListeners();
  }

  @override
  void dispose() {
    _driveTimer?.cancel();
    super.dispose();
  }
}
