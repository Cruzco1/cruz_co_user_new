import 'dart:convert';

NotificationResponse notificationResponseFromJson(String str) =>
    NotificationResponse.fromJson(json.decode(str));

String notificationResponseToJson(NotificationResponse data) =>
    json.encode(data.toJson());

class NotificationResponse {
  int statusCode;
  String message;
  NotificationDataWrapper data;

  NotificationResponse({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) =>
      NotificationResponse(
        statusCode: json["status_code"] ?? 0,
        message: json["message"] ?? "",
        data: NotificationDataWrapper.fromJson(json["data"] ?? {}),
      );

  Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "data": data.toJson(),
      };
}

class NotificationDataWrapper {
  int currentPage;
  List<NotificationData> data;
  String firstPageUrl;
  int from;
  int lastPage;
  String lastPageUrl;
  List<PaginationLink> links;
  String? nextPageUrl;
  String path;
  int perPage;
  String? prevPageUrl;
  int to;
  int total;

  NotificationDataWrapper({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    required this.links,
    this.nextPageUrl,
    required this.path,
    required this.perPage,
    this.prevPageUrl,
    required this.to,
    required this.total,
  });

  factory NotificationDataWrapper.fromJson(Map<String, dynamic> json) =>
      NotificationDataWrapper(
        currentPage: json["current_page"] ?? 1,
        data: List<NotificationData>.from(
            (json["data"] ?? []).map((x) => NotificationData.fromJson(x))),
        firstPageUrl: json["first_page_url"] ?? "",
        from: json["from"] ?? 0,
        lastPage: json["last_page"] ?? 1,
        lastPageUrl: json["last_page_url"] ?? "",
        links: List<PaginationLink>.from(
            (json["links"] ?? []).map((x) => PaginationLink.fromJson(x))),
        nextPageUrl: json["next_page_url"],
        path: json["path"] ?? "",
        perPage: json["per_page"] ?? 10,
        prevPageUrl: json["prev_page_url"],
        to: json["to"] ?? 0,
        total: json["total"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "first_page_url": firstPageUrl,
        "from": from,
        "last_page": lastPage,
        "last_page_url": lastPageUrl,
        "links": List<dynamic>.from(links.map((x) => x.toJson())),
        "next_page_url": nextPageUrl,
        "path": path,
        "per_page": perPage,
        "prev_page_url": prevPageUrl,
        "to": to,
        "total": total,
      };
}

class PaginationLink {
  String? url;
  String label;
  bool active;

  PaginationLink({
    this.url,
    required this.label,
    required this.active,
  });

  factory PaginationLink.fromJson(Map<String, dynamic> json) => PaginationLink(
        url: json["url"],
        label: json["label"] ?? "",
        active: json["active"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "url": url,
        "label": label,
        "active": active,
      };
}

class NotificationData {
  int id;
  int userId;
  int? driverId;
  String type;
  bool isSeen;
  String title;
  String body;
  String createdAt;
  String updatedAt;

  NotificationData({
    required this.id,
    required this.userId,
    this.driverId,
    required this.type,
    required this.isSeen,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) =>
      NotificationData(
        id: json["id"] ?? 0,
        userId: json["user_id"] ?? 0,
        driverId: json["driver_id"],
        type: json["type"] ?? "",
        isSeen: _parseBool(json["is_seen"]),
        title: json["title"] ?? "",
        body: json["body"] ?? "",
        createdAt: json["created_at"] ?? "",
        updatedAt: json["updated_at"] ?? "",
      );

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value == 1;
    return false;
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "driver_id": driverId,
        "type": type,
        "is_seen": isSeen,
        "title": title,
        "body": body,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}
