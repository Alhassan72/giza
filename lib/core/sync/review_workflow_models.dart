import 'package:equatable/equatable.dart';

class ReviewNote extends Equatable {
  final int? id;
  final int auditId;
  final String auditNumber;
  final String pageType; // 'checklist' | 'report'
  final String fieldKey;
  final String fieldLabel;
  final String note;
  final String authorName;
  final String createdAt;

  const ReviewNote({
    this.id,
    required this.auditId,
    required this.auditNumber,
    required this.pageType,
    required this.fieldKey,
    required this.fieldLabel,
    required this.note,
    required this.authorName,
    required this.createdAt,
  });

  factory ReviewNote.fromMap(Map<String, dynamic> m) => ReviewNote(
    id: m['id'] as int?,
    auditId: (m['audit_id'] as int?) ?? 0,
    auditNumber: (m['audit_number'] as String?) ?? '',
    pageType: (m['page_type'] as String?) ?? '',
    fieldKey: (m['field_key'] as String?) ?? '',
    fieldLabel: (m['field_label'] as String?) ?? '',
    note: (m['note'] as String?) ?? '',
    authorName: (m['author_name'] as String?) ?? '',
    createdAt: (m['created_at'] as String?) ?? '',
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'audit_id': auditId,
    'audit_number': auditNumber,
    'page_type': pageType,
    'field_key': fieldKey,
    'field_label': fieldLabel,
    'note': note,
    'author_name': authorName,
    'created_at': createdAt,
  };

  @override
  List<Object?> get props => [
    id,
    auditId,
    auditNumber,
    pageType,
    fieldKey,
    fieldLabel,
    note,
    authorName,
    createdAt,
  ];
}

class AppNotification extends Equatable {
  final int? id;
  final String recipientUsername;
  final String senderName;
  final String title;
  final String message;
  final String auditNumber;
  final String type;
  final bool isRead;
  final String createdAt;

  const AppNotification({
    this.id,
    required this.recipientUsername,
    required this.senderName,
    required this.title,
    required this.message,
    required this.auditNumber,
    required this.type,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
    id: m['id'] as int?,
    recipientUsername: (m['recipient_username'] as String?) ?? '',
    senderName: (m['sender_name'] as String?) ?? '',
    title: (m['title'] as String?) ?? '',
    message: (m['message'] as String?) ?? '',
    auditNumber: (m['audit_number'] as String?) ?? '',
    type: (m['type'] as String?) ?? '',
    isRead: (m['is_read'] as int? ?? 0) == 1,
    createdAt: (m['created_at'] as String?) ?? '',
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'recipient_username': recipientUsername,
    'sender_name': senderName,
    'title': title,
    'message': message,
    'audit_number': auditNumber,
    'type': type,
    'is_read': isRead ? 1 : 0,
    'created_at': createdAt,
  };

  @override
  List<Object?> get props => [
    id,
    recipientUsername,
    senderName,
    title,
    message,
    auditNumber,
    type,
    isRead,
    createdAt,
  ];
}
