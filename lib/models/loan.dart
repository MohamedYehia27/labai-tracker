import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';
import 'localized_text.dart';

/// A borrowing record. Firestore collection `loans`.
class Loan {
  const Loan({
    required this.id,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.category,
    required this.userId,
    required this.userName,
    required this.status,
    required this.borrowedAt,
    required this.dueAt,
    this.returnedAt,
    this.missingComponents = const [],
    this.chargedComponents = const [],
    this.pickupBranch,
    this.holdUntil,
    this.itemNameI18n = const LText.empty(),
  });

  final String id;
  final String itemId;
  final String itemCode;
  final String itemName;

  /// Optional translations of [itemName], for display only.
  final LText itemNameI18n;
  final ItemCategory category;
  final String userId;
  final String userName;
  final LoanStatus status;
  final DateTime borrowedAt;
  final DateTime dueAt;
  final DateTime? returnedAt;

  /// Components that were not confirmed at return.
  final List<String> missingComponents;

  /// Missing components that were not reported within 24 hours (FR-13).
  final List<String> chargedComponents;

  /// Only for reserved loans: where to pick the item up and until when it is
  /// held. TODO: the reservation flow that creates these arrives later.
  final String? pickupBranch;
  final DateTime? holdUntil;

  String titleFor(String lang) =>
      itemNameI18n.isEmpty ? itemName : itemNameI18n.of(lang);

  bool get isActive => status == LoanStatus.active;

  factory Loan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Loan(
      id: doc.id,
      itemId: data['itemId'] as String? ?? '',
      itemCode: data['itemCode'] as String? ?? '',
      itemName: data['itemName'] as String? ?? '',
      itemNameI18n: LText.fromRaw(data['itemNameI18n']),
      category: ItemCategoryX.fromKey(data['category']),
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      status: LoanStatusX.fromKey(data['status']),
      borrowedAt: _toDate(data['borrowedAt']) ?? DateTime.now(),
      dueAt: _toDate(data['dueAt']) ?? DateTime.now(),
      returnedAt: _toDate(data['returnedAt']),
      missingComponents: _toStrings(data['missingComponents']),
      chargedComponents: _toStrings(data['chargedComponents']),
      pickupBranch: data['pickupBranch'] as String?,
      holdUntil: _toDate(data['holdUntil']),
    );
  }

  static DateTime? _toDate(Object? value) =>
      value is Timestamp ? value.toDate() : null;

  static List<String> _toStrings(Object? value) =>
      (value as List?)?.map((e) => e.toString()).toList() ?? const [];
}
