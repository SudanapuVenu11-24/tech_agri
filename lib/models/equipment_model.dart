class EquipmentModel {
  final String equipmentId;
  final String name;
  final String category;
  final double price;
  final String image;
  final String location;
  final bool availability;
  final String ownerId;
  final String description;

  EquipmentModel({
    required this.equipmentId,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    required this.location,
    required this.availability,
    required this.ownerId,
    this.description = '',
  });

  factory EquipmentModel.fromMap(Map<String, dynamic> map) {
    return EquipmentModel(
      equipmentId: map['equipmentId'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      image: map['image'] ?? '',
      location: map['location'] ?? '',
      availability: map['availability'] ?? true,
      ownerId: map['ownerId'] ?? '',
      description: map['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'equipmentId': equipmentId,
      'name': name,
      'category': category,
      'price': price,
      'image': image,
      'location': location,
      'availability': availability,
      'ownerId': ownerId,
      'description': description,
    };
  }
}
