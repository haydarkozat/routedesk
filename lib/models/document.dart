enum DocumentType { irsaliye, gumruk, cmr, fatura, sigorta, diger }

enum DocumentStatus { bekliyor, onaylandi, hata, yukleniyor }

class Document {
  final String id;
  final DocumentType type;
  final String title;
  final DocumentStatus status;
  final DateTime timestamp;
  final String? notes;
  final bool isCompleted;

  Document({
    required this.id,
    required this.type,
    required this.title,
    required this.status,
    required this.timestamp,
    this.notes,
    this.isCompleted = false,
  });

  Document copyWith({
    String? id,
    DocumentType? type,
    String? title,
    DocumentStatus? status,
    DateTime? timestamp,
    String? notes,
    bool? isCompleted,
  }) {
    return Document(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  String get typeLabel {
    switch (type) {
      case DocumentType.irsaliye:
        return 'İrsaliye';
      case DocumentType.gumruk:
        return 'Gümrük';
      case DocumentType.cmr:
        return 'CMR';
      case DocumentType.fatura:
        return 'Fatura';
      case DocumentType.sigorta:
        return 'Sigorta';
      case DocumentType.diger:
        return 'Diğer';
    }
  }

  String get statusLabel {
    switch (status) {
      case DocumentStatus.bekliyor:
        return 'Bekliyor';
      case DocumentStatus.onaylandi:
        return 'Onaylandı';
      case DocumentStatus.hata:
        return 'Hata';
      case DocumentStatus.yukleniyor:
        return 'Yükleniyor';
    }
  }
}
