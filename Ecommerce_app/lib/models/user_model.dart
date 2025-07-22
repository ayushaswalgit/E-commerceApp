import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:hive/hive.dart';


@HiveType(typeId: 0)
class UserModel extends HiveObject {

  @HiveField(0)
  final String uid;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String role;
  @HiveField(3)
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.role,
    required this.email,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      role: map['role'] ?? "",
      email: map['email'] ?? "",
      createdAt: map['createdAt'] != null ? (map['createdAt'] as Timestamp)
          .toDate() : null,

    );
  }


  Map<String, dynamic> toMap() {
    return {

      'email': email,
      'role': role,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

}
