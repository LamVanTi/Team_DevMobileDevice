import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String title;
  final int price;
  final int area;
  final String address;
  final String city;
  final String district;
  final String type;
  final String description;
  final String coverImage;
  final List<String> images;
  final String ownerId;
  final Timestamp createdAt;

  Room({
    required this.id,
    required this.title,
    required this.price,
    required this.area,
    required this.address,
    required this.city,
    required this.district,
    required this.type,
    required this.description,
    required this.coverImage,
    required this.images,
    required this.ownerId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'area': area,
      'address': address,
      'city': city,
      'district': district,
      'type': type,
      'description': description,
      'coverImage': coverImage,
      'images': images,
      'ownerId': ownerId,
      'createdAt': createdAt,
    };
  }

  factory Room.fromMap(String id, Map<String, dynamic> map) {
    return Room(
      id: id,
      title: map['title'],
      price: map['price'],
      area: map['area'],
      address: map['address'],
      city: map['city'],
      district: map['district'],
      type: map['type'],
      description: map['description'] ?? '',
      coverImage: map['coverImage'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      ownerId: map['ownerId'],
      createdAt: map['createdAt'],
    );
  }
}
