// models/delivery_info_model.dart
class DeliveryInfoModel {
  final SenderInfo sender;
  final ReceiverInfo receiver;

  DeliveryInfoModel({
    required this.sender,
    required this.receiver,
  });

  Map<String, dynamic> toJson() {
    return {
      'sender': sender.toJson(),
      'receiver': receiver.toJson(),
    };
  }
}

class SenderInfo {
  final String name;
  final String phoneNumber;
  final String address;
  final double latitude;
  final double longitude;
  final bool saveDetails;

  SenderInfo({
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.saveDetails = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'saveDetails': saveDetails,
    };
  }
}

class ReceiverInfo {
  final String name;
  final String phoneNumber;
  final String address;
  final double latitude;
  final double longitude;

  ReceiverInfo({
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
