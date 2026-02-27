// To parse this JSON data, do
//
//     final getCartViewResponseFromJson = getCartViewResponseFromJsonFromJson(jsonString);

import 'dart:convert';

GetCartViewResponseFromJson getCartViewResponseFromJsonFromJson(String str) =>
    GetCartViewResponseFromJson.fromJson(json.decode(str));

String getCartViewResponseFromJsonToJson(GetCartViewResponseFromJson data) =>
    json.encode(data.toJson());

class GetCartViewResponseFromJson {
  GetCartViewResponseFromJson({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  int statusCode;
  String message;
  Data data;

  factory GetCartViewResponseFromJson.fromJson(Map<String, dynamic> json) =>
      GetCartViewResponseFromJson(
        statusCode: json["statusCode"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "data": data.toJson(),
      };
}

class Data {
  Data({
    required this.userId,
    required this.paymentId,
    required this.customerAccount,
    required this.cardNo,
    required this.paymentType,
    required this.defaultCard,
    required this.updatedAt,
    required this.createdAt,
    required this.id,
  });

  int userId;
  String paymentId;
  String customerAccount;
  String cardNo;
  String paymentType;
  int defaultCard;
  DateTime updatedAt;
  DateTime createdAt;
  int id;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        userId: json["user_id"],
        paymentId: json["payment_id"],
        customerAccount: json["customer_account"],
        cardNo: json["card_no"],
        paymentType: json["payment_type"],
        defaultCard: json["default_card"],
        updatedAt: DateTime.parse(json["updated_at"]),
        createdAt: DateTime.parse(json["created_at"]),
        id: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "payment_id": paymentId,
        "customer_account": customerAccount,
        "card_no": cardNo,
        "payment_type": paymentType,
        "default_card": defaultCard,
        "updated_at": updatedAt.toIso8601String(),
        "created_at": createdAt.toIso8601String(),
        "id": id,
      };
}
