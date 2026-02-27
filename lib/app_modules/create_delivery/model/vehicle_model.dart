class VehicleFare {
  final int id;
  final int vehicleId;
  final double baseFare;
  final double distanceUnit;
  final double timeUnit;
  final String createdAt;
  final String updatedAt;

  VehicleFare({
    required this.id,
    required this.vehicleId,
    required this.baseFare,
    required this.distanceUnit,
    required this.timeUnit,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VehicleFare.fromJson(Map<String, dynamic> json) {
    return VehicleFare(
      id: json['id'] ?? 0,
      vehicleId: json['vehicle_id'] ?? 0,
      baseFare: (json['base_fare'] ?? 0).toDouble(),
      distanceUnit: (json['distance_unit'] ?? 0).toDouble(),
      timeUnit: (json['time_unit'] ?? 0).toDouble(),
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class VehicleModel {
  final int id;
  final String name;
  final String logo;
  final String createdAt;
  final String updatedAt;
  final VehicleFare? fare;

  VehicleModel({
    required this.id,
    required this.name,
    required this.logo,
    required this.createdAt,
    required this.updatedAt,
    this.fare,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      logo: json['logo'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      fare: json['fare'] != null ? VehicleFare.fromJson(json['fare']) : null,
    );
  }

  // Convert to the format used in UI
  Map<String, dynamic> toVehicleOption({
    String? estimatedTime,
    String? description,
  }) {
    return {
      'id': id,
      'name': name,
      'description': description ?? _getDefaultDescription(name),
      'image': logo.isNotEmpty ? logo : _getDefaultImage(name),
      'price': fare?.baseFare.toStringAsFixed(0) ?? '0',
      'time': estimatedTime ?? '20 mins',
      'baseFare': fare?.baseFare ?? 0.0,
      'distanceUnit': fare?.distanceUnit ?? 0.0,
      'timeUnit': fare?.timeUnit ?? 0.0,
    };
  }

  String _getDefaultDescription(String vehicleName) {
    switch (vehicleName.toLowerCase()) {
      case 'car':
        return 'Transport for Documents, Food, Hand-carry items & other small products';
      case 'midsize':
      case 'truck':
        return 'Transport larger items like Boxes, TV, Appliances or other materials';
      case 'box truck':
        return 'Transport larger quantities of things for shifting and moving stuff';
      default:
        return 'Reliable delivery service for your items';
    }
  }

  String _getDefaultImage(String vehicleName) {
    switch (vehicleName.toLowerCase()) {
      case 'car':
        return 'assets/images/car.png';
      case 'midsize':
        return 'assets/images/midsize.png';
      case 'truck':
      case 'box truck':
        return 'assets/images/truck.png';
      default:
        return 'assets/images/car.png';
    }
  }
}

class VehicleCategory {
  final int id;
  final String type;
  final String createdAt;
  final String updatedAt;

  VehicleCategory({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VehicleCategory.fromJson(Map<String, dynamic> json) {
    return VehicleCategory(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class VehicleResponse {
  final int statusCode;
  final String message;
  final List<VehicleModel> vehicles;
  final double serviceFee;
  final List<VehicleCategory> vehicleCategories;

  VehicleResponse({
    required this.statusCode,
    required this.message,
    required this.vehicles,
    required this.serviceFee,
    required this.vehicleCategories,
  });

  factory VehicleResponse.fromJson(Map<String, dynamic> json) {
    // Extract the data object
    final dataObject = json['data'] as Map<String, dynamic>? ?? {};
    
    return VehicleResponse(
      statusCode: json['status_code'] is String
          ? int.tryParse(json['status_code']) ?? 0
          : json['status_code'] ?? 0,
      message: json['message'] ?? '',
      // Parse vehicles from data.vehicles
      vehicles: (dataObject['vehicles'] as List<dynamic>?)
              ?.map((item) => VehicleModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      // Parse service_fee
      serviceFee: (dataObject['service_fee'] ?? 0).toDouble(),
      // Parse vehicle_category
      vehicleCategories: (dataObject['vehicle_category'] as List<dynamic>?)
              ?.map((item) => VehicleCategory.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
  
  // Backward compatibility: alias for vehicles
  List<VehicleModel> get data => vehicles;
}