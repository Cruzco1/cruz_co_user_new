import 'dart:convert';

AuthApiResponse authApiResponseFromJson(String str) =>
    AuthApiResponse.fromJson(json.decode(str));

String authApiResponseToJson(AuthApiResponse data) =>
    json.encode(data.toJson());

class AuthApiResponse {
  int status;
  UserData? data;
  String message;

  AuthApiResponse({
    required this.status,
    required this.data,
    required this.message,
  });

  factory AuthApiResponse.fromJson(Map<String, dynamic> json) =>
      AuthApiResponse(
        status: json["status_code"] ?? 0,
        data: json["data"] != null && json["data"] is Map<String, dynamic>
            ? UserData.fromJson(json["data"])
            : null,
        message: json["message"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "data": data?.toJson(),
        "message": message,
      };
}

class UserData {
  int id;
  String firstName;
  String lastName;
  String email;
  String gender;
  String deviceToken;
  dynamic image;
  String phone;
  String stripeCustomerId;

  String blocked;
  String type;
  DateTime createdAt;
  DateTime updatedAt;
  String token;

  UserData({
    required this.id,
    required this.stripeCustomerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.deviceToken,
    required this.image,
    required this.phone,
    required this.blocked,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    required this.token,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
        id: json["id"],
        firstName: json["first_name"] ?? '',
        lastName: json["last_name"] ?? '',
        email: json["email"] ?? '',
        gender: json["gender"] ?? '',
        stripeCustomerId: json['stripe_customer_id'] ?? '',
        deviceToken: json["device_token"] ?? '',
        image: json["image"],
        phone: json["phone"] ?? '',
        blocked: json["blocked"].toString(),
        type: json["type"] ?? '',
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        token: json["token"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "gender": gender,
        'stripe_customer_id': stripeCustomerId,
        "device_token": deviceToken,
        "image": image,
        "phone": phone,
        "blocked": blocked,
        "type": type,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "token": token,
      };
}
