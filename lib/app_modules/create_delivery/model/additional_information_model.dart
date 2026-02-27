class PackageInformation {
  final String parcelType;
  final double weight;
  final String weightUnit;
  final int quantity;
  final String? additionalNotes;
  final List<String> images;

  PackageInformation({
    required this.parcelType,
    required this.weight,
    required this.weightUnit,
    required this.quantity,
    this.additionalNotes,
    required this.images,
  });

  Map<String, dynamic> toJson() {
    return {
      'parcelType': parcelType,
      'weight': weight,
      'weightUnit': weightUnit,
      'quantity': quantity,
      'additionalNotes': additionalNotes,
      'images': images,
    };
  }

  factory PackageInformation.fromJson(Map<String, dynamic> json) {
    return PackageInformation(
      parcelType: json['parcelType'] ?? '',
      weight: (json['weight'] ?? 0.0).toDouble(),
      weightUnit: json['weightUnit'] ?? 'kg',
      quantity: json['quantity'] ?? 1,
      additionalNotes: json['additionalNotes'],
      images: List<String>.from(json['images'] ?? []),
    );
  }

  bool get isValid {
    return parcelType.isNotEmpty && weight > 0 && quantity > 0;
  }

  @override
  String toString() {
    return 'PackageInformation(parcelType: $parcelType, weight: $weight $weightUnit, quantity: $quantity)';
  }
}
