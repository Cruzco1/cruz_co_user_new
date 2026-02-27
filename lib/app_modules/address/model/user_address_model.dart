// To parse this JSON data, do
//
//     final userAddressesResponse = userAddressesResponseFromJson(jsonString);

import 'dart:convert';

UserAddressesResponse userAddressesResponseFromJson(String str) =>
    UserAddressesResponse.fromJson(json.decode(str));

String userAddressesResponseToJson(UserAddressesResponse data) =>
    json.encode(data.toJson());

class UserAddressesResponse {
  int statusCode;
  String message;
  List<AddressClass> data;

  UserAddressesResponse({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory UserAddressesResponse.fromJson(Map<String, dynamic> json) =>
      UserAddressesResponse(
        statusCode: json["status_code"],
        message: json["message"],
        data: json["data"] != null
            ? List<AddressClass>.from(
                json["data"].map((x) => AddressClass.fromJson(x)))
            : [], // fallback to empty list if data is null
      );

  Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}


class AddressClass {
  int id;
  String title;
  int userId;
  String completeAddress;
  double latitude;
  double longitude;
  DateTime createdAt;
  DateTime updatedAt;

  AddressClass({
    required this.id,
    required this.title,
    required this.userId,
    required this.completeAddress,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AddressClass.fromJson(Map<String, dynamic> json) => AddressClass(
        id: json["id"],
        title: json["title"],
        userId: json["user_id"],
        completeAddress: json["complete_address"],
        latitude: double.tryParse(json["latitude"].toString()) ?? 0.0,
        longitude: double.tryParse(json["longitude"].toString()) ?? 0.0,
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "user_id": userId,
        "complete_address": completeAddress,
        "latitude": latitude,
        "longitude": longitude,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}

enum City { EMPTY, LAHORE }

final cityValues = EnumValues({"": City.EMPTY, "Lahore": City.LAHORE});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
