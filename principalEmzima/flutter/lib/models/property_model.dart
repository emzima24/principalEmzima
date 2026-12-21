class Property {
  final String id;
  final String clientId;
  final String shortAddress;
  final double price;
  final String zipCode;
  final int bedrooms;
  final int bathrooms;
  final int area;
  final String description;
  final String status; // 'Available' | 'InNegotiation'
  final bool isActive;
  final DateTime createdAt;
  final String imageAsset;

  const Property({
    required this.id,
    required this.clientId,
    required this.shortAddress,
    required this.price,
    required this.zipCode,
    required this.bedrooms,
    required this.bathrooms,
    required this.area,
    required this.description,
    required this.status,
    required this.isActive,
    required this.createdAt,
    required this.imageAsset,
  });

  Property copyWith({
    String? id,
    String? clientId,
    String? shortAddress,
    double? price,
    String? zipCode,
    int? bedrooms,
    int? bathrooms,
    int? area,
    String? description,
    String? status,
    bool? isActive,
    DateTime? createdAt,
    String? imageAsset,
  }) {
    return Property(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      shortAddress: shortAddress ?? this.shortAddress,
      price: price ?? this.price,
      zipCode: zipCode ?? this.zipCode,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      area: area ?? this.area,
      description: description ?? this.description,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      imageAsset: imageAsset ?? this.imageAsset,
    );
  }

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: (json['id'] ?? '').toString(),
      clientId: (json['clientId'] ?? '').toString(),
      shortAddress: (json['shortAddress'] ?? '').toString(),
      price: double.tryParse((json['price'] ?? '0').toString()) ?? 0.0,
      zipCode: (json['zipCode'] ?? '').toString(),
      bedrooms: int.tryParse((json['bedrooms'] ?? '0').toString()) ?? 0,
      bathrooms: int.tryParse((json['bathrooms'] ?? '0').toString()) ?? 0,
      area: int.tryParse((json['area'] ?? '0').toString()) ?? 0,
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? 'Available').toString(),
      isActive: _parseBool(json['isActive'], defaultValue: true),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      imageAsset: (json['imageAsset'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'shortAddress': shortAddress,
      'price': price,
      'zipCode': zipCode,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'area': area,
      'description': description,
      'status': status,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'imageAsset': imageAsset,
    };
  }

  factory Property.fromSheetRow(List<dynamic> row) {
    String cell(int index) =>
        index < row.length ? row[index].toString().trim() : '';

    return Property(
      id: cell(0),
      clientId: cell(1),
      shortAddress: cell(2),
      price: double.tryParse(cell(3).replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0,
      zipCode: cell(4),
      bedrooms: int.tryParse(cell(5)) ?? 0,
      bathrooms: int.tryParse(cell(6)) ?? 0,
      area: int.tryParse(cell(7)) ?? 0,
      description: cell(8),
      status: cell(9).isEmpty ? 'Available' : cell(9),
      isActive: _parseBool(cell(10), defaultValue: true),
      createdAt: DateTime.tryParse(cell(11)) ?? DateTime.now(),
      imageAsset: cell(12),
    );
  }

  List<dynamic> toSheetRow() {
    return [
      id,
      clientId,
      shortAddress,
      price,
      zipCode,
      bedrooms,
      bathrooms,
      area,
      description,
      status,
      isActive,
      createdAt.toIso8601String(),
      imageAsset,
    ];
  }

  String get displayAddress {
    final trimmed = shortAddress.trim();
    if (trimmed.isEmpty) return trimmed;
    final lastComma = trimmed.lastIndexOf(',');
    if (lastComma == -1) return trimmed;
    final tail = trimmed.substring(lastComma + 1).trim();
    return tail.isEmpty ? trimmed : tail;
  }

  String get displayTitle {
    final base = displayAddress;
    if (zipCode.trim().isEmpty) return base;
    return '$base, ${zipCode.trim()}';
  }

  static bool _parseBool(dynamic value, {required bool defaultValue}) {
    if (value == null) return defaultValue;
    final normalized = value.toString().trim().toLowerCase();
    if (normalized == 'true' ||
        normalized == '1' ||
        normalized == 'yes' ||
        normalized == 'si') {
      return true;
    }
    if (normalized == 'false' || normalized == '0' || normalized == 'no') {
      return false;
    }
    return defaultValue;
  }
}
