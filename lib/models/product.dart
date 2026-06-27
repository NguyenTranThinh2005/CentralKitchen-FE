class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;
  final String unit;
  final int category;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
    this.unit = 'portion',
    this.category = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? json['Id'] ?? '').toString(),
      name: (json['name'] ?? json['Name'] ?? '').toString(),
      description: (json['description'] ?? json['Description'] ?? '')
          .toString(),
      price:
          ((json['price'] ?? json['unitPrice'] ?? json['UnitPrice'] ?? 0)
                  as num)
              .toDouble(),
      imageUrl:
          (json['image_url'] ?? json['imageUrl'] ?? json['ImageUrl'] ?? '')
              .toString(),
      isAvailable:
          (json['is_available'] ??
                  json['isAvailable'] ??
                  json['isActive'] ??
                  json['IsActive'] ??
                  true)
              as bool,
      unit: (json['unit'] ?? json['Unit'] ?? 'portion').toString(),
      category: _parseCategory(json['category'] ?? json['Category']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'unit': unit,
      'category': category,
    };
  }

  Map<String, dynamic> toBackendJson() {
    final data = {
      'name': name,
      'description': description,
      'unit': unit,
      'unitPrice': price,
      'category': category,
      'isActive': isAvailable,
    };

    if (_isUuid(id)) {
      data['id'] = id;
    }

    return data;
  }

  static bool _isUuid(String value) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
  }

  static int _parseCategory(dynamic value) {
    if (value is int) return value;
    final normalized = value?.toString().toLowerCase();
    switch (normalized) {
      case 'food':
        return 0;
      case 'drink':
        return 1;
      case 'dessert':
        return 2;
      case 'ingredient':
        return 3;
      case 'other':
        return 4;
      case 'semi_finished':
      case 'semifinished':
        return 5;
      default:
        return 0;
    }
  }
}
