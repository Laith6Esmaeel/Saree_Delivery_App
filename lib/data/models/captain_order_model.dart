import 'package:equatable/equatable.dart';
import '../../core/config/api_config.dart';

class SubOrderProductItem extends Equatable {
  final String productName;
  final int quantity;
  final double unitPrice;
  final String? itemNote;

  const SubOrderProductItem({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.itemNote,
  });

  factory SubOrderProductItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    return SubOrderProductItem(
      productName: product?['name']?.toString() ?? 'صنف',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: double.tryParse(json['unit_price'].toString()) ?? 0.0,
      itemNote: json['item_note']?.toString(),
    );
  }

  @override
  List<Object?> get props => [productName, quantity, unitPrice, itemNote];
}

class CaptainSubOrderModel extends Equatable {
  final int id;
  final int pickupSequence;
  final String pickupStatus; // PENDING | ARRIVED | PICKED_UP
  final double storeSubtotal;
  final String storeName;
  final String storeAddress;
  final double storeLat;
  final double storeLng;
  final List<SubOrderProductItem> items;

  const CaptainSubOrderModel({
    required this.id,
    required this.pickupSequence,
    required this.pickupStatus,
    required this.storeSubtotal,
    required this.storeName,
    required this.storeAddress,
    required this.storeLat,
    required this.storeLng,
    this.items = const [],
  });

  factory CaptainSubOrderModel.fromJson(Map<String, dynamic> json) {
    final store = json['store'] as Map<String, dynamic>?;
    return CaptainSubOrderModel(
      id: (json['id'] ?? json['sub_order_id'] as num).toInt(),
      pickupSequence: (json['pickup_sequence'] ?? json['sequence'] as num?)?.toInt() ?? 1,
      pickupStatus: json['pickup_status']?.toString() ?? 'PENDING',
      storeSubtotal: double.tryParse((json['store_subtotal'] ?? json['subtotal']).toString()) ?? 0.0,
      storeName: json['store_name']?.toString() ?? store?['name']?.toString() ?? 'متجر',
      storeAddress: json['address_text']?.toString() ?? store?['address_text']?.toString() ?? '',
      storeLat: double.tryParse((json['latitude'] ?? store?['latitude']).toString()) ?? 33.5138,
      storeLng: double.tryParse((json['longitude'] ?? store?['longitude']).toString()) ?? 36.2765,
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => SubOrderProductItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, pickupSequence, pickupStatus, storeSubtotal, storeName, items];
}

class CaptainInvoiceModel extends Equatable {
  final int id;
  final String vendorName;
  final String vendorPhone;
  final double itemsTotal;
  final double grandTotal;
  final String? receiptImageUrl;

  const CaptainInvoiceModel({
    required this.id,
    required this.vendorName,
    required this.vendorPhone,
    required this.itemsTotal,
    required this.grandTotal,
    this.receiptImageUrl,
  });

  factory CaptainInvoiceModel.fromJson(Map<String, dynamic> json) {
    return CaptainInvoiceModel(
      id: (json['id'] as num).toInt(),
      vendorName: json['vendor_name']?.toString() ?? '',
      vendorPhone: json['vendor_phone']?.toString() ?? '',
      itemsTotal: double.tryParse(json['items_total'].toString()) ?? 0.0,
      grandTotal: double.tryParse(json['grand_total'].toString()) ?? 0.0,
      receiptImageUrl: ApiConfig.resolveStorageUrl(json['receipt_image_url']?.toString()),
    );
  }

  @override
  List<Object?> get props => [id, vendorName, vendorPhone, grandTotal];
}

class CaptainOrderModel extends Equatable {
  final int id;
  final String orderNumber;
  final String orderType; // store_order | custom_errand
  final String orderTypeLabel;
  final String? errandCategory;
  final String? errandDescription;
  final String? errandAttachmentUrl;
  final String? pickupAddress;
  final bool requiresCashAdvance;
  final String status;
  final double itemsTotalAmount;
  final double sharedDeliveryFee;
  final double totalCashToCollect;
  final String? cashNote;
  final String customerName;
  final String customerPhone;
  final String addressLabel;
  final String streetDetails;
  final double customerLat;
  final double customerLng;
  final List<CaptainSubOrderModel> subOrders;
  final List<CaptainInvoiceModel> invoices;

  const CaptainOrderModel({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.orderTypeLabel,
    this.errandCategory,
    this.errandDescription,
    this.errandAttachmentUrl,
    this.pickupAddress,
    required this.requiresCashAdvance,
    required this.status,
    required this.itemsTotalAmount,
    required this.sharedDeliveryFee,
    required this.totalCashToCollect,
    this.cashNote,
    required this.customerName,
    required this.customerPhone,
    required this.addressLabel,
    required this.streetDetails,
    required this.customerLat,
    required this.customerLng,
    this.subOrders = const [],
    this.invoices = const [],
  });

  bool get isCustomErrand => orderType == 'custom_errand';

  factory CaptainOrderModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>?;
    final address = (json['address'] ?? json['customer_address']) as Map<String, dynamic>?;
    final rawSubOrders = (json['sub_orders'] ?? json['stores']) as List<dynamic>? ?? [];

    return CaptainOrderModel(
      id: (json['id'] as num).toInt(),
      orderNumber: json['order_number']?.toString() ?? '',
      orderType: json['order_type']?.toString() ?? 'store_order',
      orderTypeLabel: json['order_type_label']?.toString() ?? 'طلب من المتاجر',
      errandCategory: json['errand_category']?.toString(),
      errandDescription: json['errand_description']?.toString(),
      errandAttachmentUrl: ApiConfig.resolveStorageUrl(json['errand_attachment_url']?.toString()),
      pickupAddress: json['pickup_address']?.toString(),
      requiresCashAdvance: json['requires_cash_advance'] == true || json['requires_cash_advance'] == 1,
      status: json['status']?.toString() ?? 'ASSIGNED',
      itemsTotalAmount: double.tryParse(json['items_total_amount']?.toString() ?? '0') ?? 0.0,
      sharedDeliveryFee: double.tryParse(json['shared_delivery_fee']?.toString() ?? '0') ?? 0.0,
      totalCashToCollect: double.tryParse(json['total_cash_to_collect']?.toString() ?? '0') ?? 0.0,
      cashNote: json['cash_note']?.toString(),
      customerName: customer?['name']?.toString() ?? 'عميل سريع',
      customerPhone: customer?['phone']?.toString() ?? '',
      addressLabel: address?['label']?.toString() ?? 'موقع العميل',
      streetDetails: address?['street_details']?.toString() ?? '',
      customerLat: double.tryParse(address?['latitude']?.toString() ?? '') ?? 33.5125,
      customerLng: double.tryParse(address?['longitude']?.toString() ?? '') ?? 36.2780,
      subOrders: rawSubOrders
          .map((e) => CaptainSubOrderModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      invoices: (json['invoices'] as List<dynamic>? ?? [])
          .map((e) => CaptainInvoiceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        status,
        totalCashToCollect,
        sharedDeliveryFee,
        subOrders,
        invoices,
      ];
}

class PendingOfferModel extends Equatable {
  final int assignmentId;
  final DateTime expiresAt;
  final CaptainOrderModel order;

  const PendingOfferModel({
    required this.assignmentId,
    required this.expiresAt,
    required this.order,
  });

  int get remainingSeconds {
    final diff = expiresAt.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  factory PendingOfferModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['assignment_id'] as num).toInt();
    final expiresStr = json['expires_at']?.toString() ?? DateTime.now().add(const Duration(seconds: 45)).toIso8601String();
    return PendingOfferModel(
      assignmentId: id,
      expiresAt: DateTime.tryParse(expiresStr) ?? DateTime.now().add(const Duration(seconds: 45)),
      order: CaptainOrderModel.fromJson(json['order'] as Map<String, dynamic>),
    );
  }

  @override
  List<Object?> get props => [assignmentId, expiresAt, order];
}