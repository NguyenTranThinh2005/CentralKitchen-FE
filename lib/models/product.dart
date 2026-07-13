class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      return Product(
        id: _parseString(json['id'] ?? json['productId'] ?? json['ProductId']),
        name: _parseString(json['name']),
        description: _parseString(json['description']),
        price: _parsePrice(json['price'] ?? json['unitPrice'] ?? json['UnitPrice']),
        imageUrl: _parseString(json['image_url'] ?? json['imageUrl'] ?? json['ImageUrl']),
        isAvailable: _parseBool(json['is_available'] ?? json['isActive'] ?? json['IsActive']),
      );
    } catch (e) {
      throw FormatException('Lỗi parse Product: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'description': description,
      'price': price,
      'unitPrice': price,
      'image_url': imageUrl,
      'imageUrl': imageUrl,
      'is_available': isAvailable,
      'isActive': isAvailable,
      'unit': 'Kg',
      'category': 0,
    };
    
    if (id.isNotEmpty) {
      map['id'] = id;
    }
    
    return map;
  }

  // Safe parsing helper methods
  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static double _parsePrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return true;
    if (value is bool) return value;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    if (value is num) return value != 0;
    return true;
  }
}
