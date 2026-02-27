import 'dart:convert';

UserCardListResponse userCardListResponseFromJson(String str) =>
    UserCardListResponse.fromJson(json.decode(str));

String userCardListResponseToJson(UserCardListResponse data) =>
    json.encode(data.toJson());

class UserCardListResponse {
  int statusCode;
  String message;
  List<UserCard> data;

  UserCardListResponse({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory UserCardListResponse.fromJson(Map<String, dynamic> json) =>
      UserCardListResponse(
        statusCode: json["status_code"] ?? 0,
        message: json["message"] ?? '',
        data: json["data"] == null
            ? []
            : List<UserCard>.from(
                json["data"].map((x) => UserCard.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class UserCard {
  int id;
  int userId;
  String paymentId;
  int cardNo;
  String customerAccount;
  String expMonth;
  String expYear;
  String paymentType;
  String paymentIcon;
  int defaultCard;
  int status;
  DateTime createdAt;
  DateTime updatedAt;

  UserCard({
    required this.id,
    required this.userId,
    required this.paymentId,
    required this.cardNo,
    required this.customerAccount,
    required this.expMonth,
    required this.expYear,
    required this.paymentType,
    required this.paymentIcon,
    required this.defaultCard,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserCard.fromJson(Map<String, dynamic> json) => UserCard(
        id: json["id"] ?? 0,
        userId: json["user_id"] ?? 0,
        paymentId: json["payment_id"] ?? '',
        cardNo: json["card_no"] ?? 0,
        customerAccount: json["customer_account"] ?? '',
        expMonth: json["exp_month"] ?? '',
        expYear: json["exp_year"] ?? '',
        paymentType: json["payment_type"] ?? '',
        paymentIcon: json["payment_icon"] ?? '',
        defaultCard: json["default_card"] ?? 0,
        status: json["status"] ?? 0,
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "payment_id": paymentId,
        "card_no": cardNo,
        "customer_account": customerAccount,
        "exp_month": expMonth,
        "exp_year": expYear,
        "payment_type": paymentType,
        "payment_icon": paymentIcon,
        "default_card": defaultCard,
        "status": status,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}
