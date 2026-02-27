import 'dart:convert';

// import 'package:truck_dropp/app_modules/food_delivery_module/view/product_detail/Model/procut_details_model.dart';

import 'dart:convert';

TrackOrderResponse trackOrderResponseFromJson(String str) =>
    TrackOrderResponse.fromJson(json.decode(str));

String trackOrderResponseToJson(TrackOrderResponse data) =>
    json.encode(data.toJson());

class TrackOrderResponse {
  final int statusCode;
  final String message;
  final OrderDetail data;

  TrackOrderResponse({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory TrackOrderResponse.fromJson(Map<String, dynamic> json) {
    return TrackOrderResponse(
      statusCode: json["status_code"] ?? 0,
      message: json["message"] ?? "",
      data: OrderDetail.fromJson(json["data"] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "data": data.toJson(),
      };
}

class OrderDetail {
  final int id;
  final int userId;
  final int? driverId;
  final int vehicleId;
  final String pickupAddress;
  final String pickupLat;
  final String pickupLong;
  final String pickupContactPhone;
  final String? pickupNotes;
  final String deliveryAddress;
  final String deliveryLat;
  final String deliveryLong;
  final String deliveryContactPhone;
  final String? deliveryNotes;
  final String instruction;
  final double subTotal;
  final double total;
  final double serviceFee;
  final DateTime scheduledAt;
  final DateTime? assignedAt;
  final DateTime? pickedAt;
  final DateTime? deliveredAt;
  final DateTime? canceledAt;
  final DateTime? completedAt;
  final int qty;
  final int weight;
  final String category;
  final String status;
  final String transactionId;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderDetail({
    required this.id,
    required this.userId,
    this.driverId,
    required this.vehicleId,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLong,
    required this.pickupContactPhone,
    this.pickupNotes,
    required this.deliveryAddress,
    required this.deliveryLat,
    required this.deliveryLong,
    required this.deliveryContactPhone,
    this.deliveryNotes,
    required this.instruction,
    required this.subTotal,
    required this.total,
    required this.serviceFee,
    required this.scheduledAt,
    this.assignedAt,
    this.pickedAt,
    this.deliveredAt,
    this.canceledAt,
    this.completedAt,
    required this.qty,
    required this.weight,
    required this.category,
    required this.status,
    required this.transactionId,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      id: json["id"] ?? 0,
      userId: json["user_id"] ?? 0,
      driverId: json["driver_id"],
      vehicleId: json["vehicle_id"] ?? 0,
      pickupAddress: json["pickup_address"] ?? "",
      pickupLat: json["pickup_lat"] ?? "0.0",
      pickupLong: json["pickup_long"] ?? "0.0",
      pickupContactPhone: json["pickup_contact_phone"] ?? "",
      pickupNotes: json["pickup_notes"],
      deliveryAddress: json["delivery_address"] ?? "",
      deliveryLat: json["delivery_lat"] ?? "0.0",
      deliveryLong: json["delivery_long"] ?? "0.0",
      deliveryContactPhone: json["delivery_contact_phone"] ?? "",
      deliveryNotes: json["delivery_notes"],
      instruction: json["instruction"] ?? "",
      subTotal: (json["sub_total"] as num?)?.toDouble() ?? 0.0,
      total: (json["total"] as num?)?.toDouble() ?? 0.0,
      serviceFee: (json["service_fee"] as num?)?.toDouble() ?? 0.0,
      scheduledAt:
          DateTime.tryParse(json["scheduled_at"] ?? "") ?? DateTime.now(),
      assignedAt: json["assigned_at"] != null
          ? DateTime.tryParse(json["assigned_at"])
          : null,
      pickedAt: json["picked_at"] != null
          ? DateTime.tryParse(json["picked_at"])
          : null,
      deliveredAt: json["delivered_at"] != null
          ? DateTime.tryParse(json["delivered_at"])
          : null,
      canceledAt: json["canceled_at"] != null
          ? DateTime.tryParse(json["canceled_at"])
          : null,
      completedAt: json["completed_at"] != null
          ? DateTime.tryParse(json["completed_at"])
          : null,
      qty: json["qty"] ?? 0,
      weight: json["weight"] ?? 0,
      category: json["category"] ?? "",
      status: json["status"] ?? "",
      transactionId: json["transaction_id"] ?? "",
      paymentStatus: json["payment_status"] ?? "",
      createdAt: DateTime.tryParse(json["created_at"] ?? "") ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? "") ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "driver_id": driverId,
        "vehicle_id": vehicleId,
        "pickup_address": pickupAddress,
        "pickup_lat": pickupLat,
        "pickup_long": pickupLong,
        "pickup_contact_phone": pickupContactPhone,
        "pickup_notes": pickupNotes,
        "delivery_address": deliveryAddress,
        "delivery_lat": deliveryLat,
        "delivery_long": deliveryLong,
        "delivery_contact_phone": deliveryContactPhone,
        "delivery_notes": deliveryNotes,
        "instruction": instruction,
        "sub_total": subTotal,
        "total": total,
        "service_fee": serviceFee,
        "scheduled_at": scheduledAt.toIso8601String(),
        "assigned_at": assignedAt?.toIso8601String(),
        "picked_at": pickedAt?.toIso8601String(),
        "delivered_at": deliveredAt?.toIso8601String(),
        "canceled_at": canceledAt?.toIso8601String(),
        "completed_at": completedAt?.toIso8601String(),
        "qty": qty,
        "weight": weight,
        "category": category,
        "status": status,
        "transaction_id": transactionId,
        "payment_status": paymentStatus,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}

class PaymentDetails {
  int id;
  String paymentableId;
  String paymentableType;
  String subTotal;
  String deliveryCharges;
  String discount;
  String adminCommission;
  String total;
  String driverEarning;
  String driverTip;
  String paymentMode;
  String paymentStatus;
  double? payoutAmount;
  String? providerId;
  String transactionId;
  String status;
  String createdAt;
  String updatedAt;
  String service;
  String tax;

  PaymentDetails({
    required this.id,
    required this.paymentableId,
    required this.paymentableType,
    required this.subTotal,
    required this.deliveryCharges,
    required this.discount,
    required this.adminCommission,
    required this.total,
    required this.driverEarning,
    required this.driverTip,
    required this.paymentMode,
    required this.paymentStatus,
    this.payoutAmount,
    this.providerId,
    required this.transactionId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.service,
    required this.tax,
  });

  factory PaymentDetails.fromJson(Map<String, dynamic> json) => PaymentDetails(
        id: json["id"] ?? 0,
        paymentableId: json["paymentable_id"]?.toString() ?? '0',
        paymentableType: json["paymentable_type"] ?? '',
        subTotal: json["sub_total"]?.toString() ?? '0.0',
        deliveryCharges: json["delivery_charges"]?.toString() ?? '0.0',
        discount: json["discount"]?.toString() ?? '0.0',
        adminCommission: json["admin_commission"]?.toString() ?? '0.0',
        total: json["total"]?.toString() ?? '0.0',
        driverEarning: json["driver_earning"]?.toString() ?? '0.0',
        driverTip: json["driver_tip"]?.toString() ?? '0.0',
        paymentMode: json["payment_mode"] ?? '',
        paymentStatus: json["payment_status"] ?? '',
        payoutAmount: json["payout_amount"] != null
            ? double.tryParse(json["payout_amount"].toString())
            : null,
        providerId: json["provider_id"]?.toString(),
        transactionId: json["transaction_id"] ?? '',
        status: json["status"] ?? '',
        createdAt: json["created_at"] ?? DateTime.now(),
        updatedAt: json["updated_at"] ?? DateTime.now(),
        service: json["service"]?.toString() ?? '0.0',
        tax: json["tax"]?.toString() ?? '0.0',
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "paymentable_id": paymentableId,
        "paymentable_type": paymentableType,
        "sub_total": subTotal,
        "delivery_charges": deliveryCharges,
        "discount": discount,
        "admin_commission": adminCommission,
        "total": total,
        "driver_earning": driverEarning,
        "driver_tip": driverTip,
        "payment_mode": paymentMode,
        "payment_status": paymentStatus,
        "payout_amount": payoutAmount,
        "provider_id": providerId,
        "transaction_id": transactionId,
        "status": status,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "service": service,
        "tax": tax,
      };
}

class Product {
  String name;
  int quantity;
  int price;
  List<Addons> addons;

  Product({
    required this.name,
    required this.quantity,
    required this.price,
    required this.addons,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        name: json["name"] ?? '',
        quantity: json["quantity"] ?? 0,
        price: json["price"] ?? 0,
        addons: json["addons"] != null
            ? List<Addons>.from(json["addons"].map((x) => Addons.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "quantity": quantity,
        "price": price,
        "addons": List<dynamic>.from(addons.map((x) => x.toJson())),
      };
}

class Addons {
  String title;
  String name;
  String isRequired;

  Addons({
    required this.title,
    required this.name,
    required this.isRequired,
  });

  factory Addons.fromJson(Map<String, dynamic> json) => Addons(
        title: json["title"],
        name: json["name"],
        isRequired: json["is_required"],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "name": name,
        "is_required": isRequired,
      };
}
