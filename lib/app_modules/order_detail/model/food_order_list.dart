// food_order_list.dart
import 'dart:convert';

// Main response parser function
// food_order_list.dart
import 'dart:convert';

// Main response parser function
FoodOrderListResponse foodOrderListResponseFromJson(String str) =>
    FoodOrderListResponse.fromJson(json.decode(str));

String foodOrderListResponseToJson(FoodOrderListResponse data) =>
    json.encode(data.toJson());

// Main response model
class FoodOrderListResponse {
  final int statusCode;
  final String message;
  final OrderData data;

  FoodOrderListResponse({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory FoodOrderListResponse.fromJson(Map<String, dynamic> json) =>
      FoodOrderListResponse(
        statusCode: json["status_code"] ?? 0,
        message: json["message"] ?? "",
        data: OrderData.fromJson(json["data"] ?? {}),
      );

  Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "data": data.toJson(),
      };

  // Getter for easy access to new orders
  List<NewOrder> get newOrders => data.newOrders;
}

// Order data container
class OrderData {
  final List<NewOrder> newOrders;

  OrderData({
    required this.newOrders,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) => OrderData(
        newOrders: json["new_orders"] != null
            ? List<NewOrder>.from(
                json["new_orders"].map((x) => NewOrder.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "new_orders": List<dynamic>.from(newOrders.map((x) => x.toJson())),
      };
}

// Individual order model
class NewOrder {
  final int id;
  final int userId;
  final int? driverId;
  final int vehicleId;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLong;
  final String pickupContactPhone;
  final String? pickupNotes;
  final String deliveryAddress;
  final double deliveryLat;
  final double deliveryLong;
  final String deliveryContactPhone;
  final String? deliveryNotes;
  final String? instruction;
  final double? subTotal;
  final double total;
  final double serviceFee;
  final DateTime scheduledAt;
  final DateTime? assignedAt;
  final DateTime? pickedAt;
  final DateTime? deliveredAt;
  final DateTime? canceledAt;
  final DateTime? completedAt;
  final int qty;
  final double weight;
  final String category;
  final String status;
  final String transactionId;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Vehicle? vehicle; // ✅ Add vehicle here

  NewOrder({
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
    this.instruction,
    this.subTotal,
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
    this.vehicle, // ✅ include in constructor
  });

  factory NewOrder.fromJson(Map<String, dynamic> json) {
    try {
      return NewOrder(
        id: _parseInt(json["id"]),
        userId: _parseInt(json["user_id"]),
        driverId:
            json["driver_id"] != null ? _parseInt(json["driver_id"]) : null,
        vehicleId: _parseInt(json["vehicle_id"]),
        pickupAddress: json["pickup_address"]?.toString() ?? "",
        pickupLat: _parseDouble(json["pickup_lat"]),
        pickupLong: _parseDouble(json["pickup_long"]),
        pickupContactPhone: json["pickup_contact_phone"]?.toString() ?? "",
        pickupNotes: json["pickup_notes"]?.toString(),
        deliveryAddress: json["delivery_address"]?.toString() ?? "",
        deliveryLat: _parseDouble(json["delivery_lat"]),
        deliveryLong: _parseDouble(json["delivery_long"]),
        deliveryContactPhone: json["delivery_contact_phone"]?.toString() ?? "",
        deliveryNotes: json["delivery_notes"]?.toString(),
        instruction: json["instruction"]?.toString(),
        subTotal:
            json["sub_total"] != null ? _parseDouble(json["sub_total"]) : null,
        total: _parseDouble(json["total"]),
        serviceFee: _parseDouble(json["service_fee"]),
        scheduledAt: _parseDateTime(json["scheduled_at"]),
        assignedAt: json["assigned_at"] != null
            ? _parseDateTime(json["assigned_at"])
            : null,
        pickedAt: json["picked_at"] != null
            ? _parseDateTime(json["picked_at"])
            : null,
        deliveredAt: json["delivered_at"] != null
            ? _parseDateTime(json["delivered_at"])
            : null,
        canceledAt: json["canceled_at"] != null
            ? _parseDateTime(json["canceled_at"])
            : null,
        completedAt: json["completed_at"] != null
            ? _parseDateTime(json["completed_at"])
            : null,
        qty: _parseInt(json["qty"]),
        weight: _parseDouble(json["weight"]),
        category: json["category"]?.toString() ?? "",
        status: json["status"]?.toString() ?? "",
        transactionId: json["transaction_id"]?.toString() ?? "",
        paymentStatus: json["payment_status"]?.toString() ?? "",
        createdAt: _parseDateTime(json["created_at"]),
        updatedAt: _parseDateTime(json["updated_at"]),
        vehicle: json["vehicle"] != null
            ? Vehicle.fromJson(json["vehicle"])
            : null, // ✅ parse nested vehicle
      );
    } catch (e) {
      print("Error parsing NewOrder: $e");
      print("JSON data: $json");
      rethrow;
    }
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "driver_id": driverId,
        "vehicle_id": vehicleId,
        "pickup_address": pickupAddress,
        "pickup_lat": pickupLat.toString(),
        "pickup_long": pickupLong.toString(),
        "pickup_contact_phone": pickupContactPhone,
        "pickup_notes": pickupNotes,
        "delivery_address": deliveryAddress,
        "delivery_lat": deliveryLat.toString(),
        "delivery_long": deliveryLong.toString(),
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
        "vehicle": vehicle?.toJson(), // ✅ include vehicle in JSON
      };

  // Helper methods for safe parsing (same as your code)
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}

class Vehicle {
  final int id;
  final String name;
  final String logo;
  final DateTime createdAt;
  final DateTime updatedAt;

  Vehicle({
    required this.id,
    required this.name,
    required this.logo,
    required this.createdAt,
    required this.updatedAt,
  });

  /// ✅ JSON → Model
  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] is String ? int.tryParse(json['id']) ?? 0 : json['id'],
      name: json['name'] ?? '',
      logo: json['logo'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  /// ✅ Model → JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

// ------------------- OrderDetail -------------------
class OrderDetail {
  int id;
  int orderId;
  int userId;
  int productId;
  double price;
  int quantity;
  DateTime createdAt;
  DateTime updatedAt;
  Product? product;
  List<dynamic> orderAddOns;

  OrderDetail({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.productId,
    required this.price,
    required this.quantity,
    required this.createdAt,
    required this.updatedAt,
    this.product,
    required this.orderAddOns,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) => OrderDetail(
        id: json["id"],
        orderId: json["order_id"],
        userId: json["user_id"],
        productId: json["product_id"],
        price: (json["price"] as num).toDouble(),
        quantity: json["quantity"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        product:
            json["product"] != null ? Product.fromJson(json["product"]) : null,
        orderAddOns: json["order_add_ons"] ?? [],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "order_id": orderId,
        "user_id": userId,
        "product_id": productId,
        "price": price,
        "quantity": quantity,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "product": product?.toJson(),
        "order_add_ons": orderAddOns,
      };
}

// ------------------- Product -------------------
class Product {
  int id;
  int categoryId;
  int restaurantId;
  String name;
  String image;
  bool status;
  double price;
  double discountPrice;
  String? size;
  String description;
  bool featured;
  bool isFixed;
  DateTime createdAt;
  DateTime updatedAt;

  Product({
    required this.id,
    required this.categoryId,
    required this.restaurantId,
    required this.name,
    required this.image,
    required this.status,
    required this.price,
    required this.discountPrice,
    this.size,
    required this.description,
    required this.featured,
    required this.isFixed,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json["id"],
        categoryId: json["category_id"],
        restaurantId: json["restaurant_id"],
        name: json["name"],
        image: json["image"],
        status: json["status"],
        price: (json["price"] as num).toDouble(),
        discountPrice: (json["discount_price"] as num).toDouble(),
        size: json["size"],
        description: json["description"],
        featured: json["featured"],
        isFixed: json["isFixed"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "category_id": categoryId,
        "restaurant_id": restaurantId,
        "name": name,
        "image": image,
        "status": status,
        "price": price,
        "discount_price": discountPrice,
        "size": size,
        "description": description,
        "featured": featured,
        "isFixed": isFixed,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}

// ------------------- Restaurant -------------------
class Restaurant {
  int id;
  String name;
  String logo;
  String address;
  double? deliveryFee;

  Restaurant({
    required this.id,
    required this.name,
    required this.logo,
    required this.address,
    this.deliveryFee,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        id: json["id"],
        name: json["name"],
        logo: json["logo"],
        address: json["address"],
        deliveryFee: json["delivery_fee"] != null
            ? (json["delivery_fee"] as num).toDouble()
            : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "logo": logo,
        "address": address,
        "delivery_fee": deliveryFee,
      };
}

// ------------------- Payment -------------------
class Payment {
  double subTotal;
  double deliveryCharges;
  double discount;
  double total;
  double driverTip;
  String paymentMode;
  String paymentStatus;

  Payment({
    required this.subTotal,
    required this.deliveryCharges,
    required this.discount,
    required this.total,
    required this.driverTip,
    required this.paymentMode,
    required this.paymentStatus,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        subTotal: double.tryParse(json["sub_total"]?.toString() ?? '0') ?? 0.0,
        deliveryCharges:
            double.tryParse(json["delivery_charges"]?.toString() ?? '0') ?? 0.0,
        discount: double.tryParse(json["discount"]?.toString() ?? '0') ?? 0.0,
        total: double.tryParse(json["total"]?.toString() ?? '0') ?? 0.0,
        driverTip:
            double.tryParse(json["driver_tip"]?.toString() ?? '0') ?? 0.0,
        paymentMode: json["payment_mode"] ?? '',
        paymentStatus: json["payment_status"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "sub_total": subTotal,
        "delivery_charges": deliveryCharges,
        "discount": discount,
        "total": total,
        "driver_tip": driverTip,
        "payment_mode": paymentMode,
        "payment_status": paymentStatus,
      };
}







SearchFoodOrderListResponse searchFoodOrderListResponseFromJson(String str) =>
    SearchFoodOrderListResponse.fromJson(json.decode(str));

String SearchFoodOrderListResponseFromJson(FoodOrderListResponse data) =>
    json.encode(data.toJson());

// Main response model
class SearchFoodOrderListResponse {
  final int statusCode;
  final String message;
  final List<NewOrder> data;

  SearchFoodOrderListResponse({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory SearchFoodOrderListResponse.fromJson(Map<String, dynamic> json) =>
      SearchFoodOrderListResponse(
        statusCode: json["status_code"] ?? 0,
        message: json["message"] ?? "",
        data: json["data"] != null
            ? List<NewOrder>.from(
                json["data"].map((x) => NewOrder.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}