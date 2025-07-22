import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class ProductModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  int price;

  @HiveField(4)
  int stock;

  @HiveField(5)
  String category;

  @HiveField(6)
  String createdBy;

  @HiveField(7)
  List<String> images;

  @HiveField(8)
  bool isFeatured;

  @HiveField(9)
  DateTime timestamp;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.createdBy,
    required this.images,
    required this.isFeatured,
    required this.timestamp,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: map['price'] ?? 0,
      stock: map['stock'] ?? 0,
      category: map['category'] ?? '',
      createdBy: map['createdBy'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      isFeatured: map['isFeatured'] ?? false,
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
      'createdBy': createdBy,
      'images': images,
      'isFeatured': isFeatured,
      'timestamp': timestamp,
    };
  }
}
