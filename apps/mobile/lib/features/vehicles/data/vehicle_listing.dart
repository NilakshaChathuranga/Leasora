class VehicleListing {
  const VehicleListing({
    required this.id,
    required this.name,
    required this.type,
    required this.year,
    required this.price,
    required this.location,
    required this.mileage,
  });

  final String id;
  final String name;
  final String type;
  final int year;
  final int price;
  final String location;
  final String mileage;

  factory VehicleListing.fromJson(Map<String, dynamic> json) {
    return VehicleListing(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      year: (json['year'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      location: json['location'] as String,
      mileage: json['mileage'] as String,
    );
  }
}
