import 'package:equatable/equatable.dart';

class CustodyLedgerItem extends Equatable {
  final int id;
  final String entryType; // COD_COLLECTED | CASH_SETTLED
  final double signedAmount;
  final double balanceAfter;
  final String createdAt;
  final String? orderNumber;
  final String? receiptNumber;

  const CustodyLedgerItem({
    required this.id,
    required this.entryType,
    required this.signedAmount,
    required this.balanceAfter,
    required this.createdAt,
    this.orderNumber,
    this.receiptNumber,
  });

  bool get isCollection => entryType == 'COD_COLLECTED';

  factory CustodyLedgerItem.fromJson(Map<String, dynamic> json) {
    final order = json['order'] as Map<String, dynamic>?;
    final settlement = json['settlement'] as Map<String, dynamic>?;
    return CustodyLedgerItem(
      id: (json['id'] as num).toInt(),
      entryType: json['entry_type']?.toString() ?? 'COD_COLLECTED',
      signedAmount: double.tryParse(json['signed_amount'].toString()) ?? 0.0,
      balanceAfter: double.tryParse(json['balance_after'].toString()) ?? 0.0,
      createdAt: json['created_at']?.toString() ?? '',
      orderNumber: order?['order_number']?.toString(),
      receiptNumber: settlement?['receipt_number']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, entryType, signedAmount, balanceAfter, createdAt];
}

class CustodySummaryModel extends Equatable {
  final double currentCashCustody;
  final double maxCashLimit;
  final double remainingCapacity;
  final double usagePercentage;
  final bool isNearLimit;
  final bool isBlockedByLimit;
  final List<CustodyLedgerItem> ledger;

  const CustodySummaryModel({
    required this.currentCashCustody,
    required this.maxCashLimit,
    required this.remainingCapacity,
    required this.usagePercentage,
    required this.isNearLimit,
    required this.isBlockedByLimit,
    this.ledger = const [],
  });

  factory CustodySummaryModel.fromJson(Map<String, dynamic> json) {
    return CustodySummaryModel(
      currentCashCustody: double.tryParse(json['current_cash_custody'].toString()) ?? 0.0,
      maxCashLimit: double.tryParse(json['max_cash_limit'].toString()) ?? 500000.0,
      remainingCapacity: double.tryParse(json['remaining_capacity'].toString()) ?? 0.0,
      usagePercentage: double.tryParse(json['usage_percentage'].toString()) ?? 0.0,
      isNearLimit: json['is_near_limit'] == true,
      isBlockedByLimit: json['is_blocked_by_limit'] == true,
      ledger: (json['ledger'] as List<dynamic>? ?? [])
          .map((e) => CustodyLedgerItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        currentCashCustody,
        maxCashLimit,
        remainingCapacity,
        usagePercentage,
        isNearLimit,
        isBlockedByLimit,
        ledger,
      ];
}