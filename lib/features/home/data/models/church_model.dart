import 'package:cloud_firestore/cloud_firestore.dart';

class ChurchModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String denomination; // orthodox / catholic / evangelical
  final String areaAr;
  final String areaEn;
  final String addressAr;
  final String addressEn;
  final String phone;
  final double latitude;
  final double longitude;
  final String descriptionAr;
  final String descriptionEn;
  final bool isHistoric;
  final bool hasMiracles;
  final String miraclesAr;
  final String miraclesEn;
  final List<String> massTimes;
  final List<String> images;
  final double rating;
  double? distanceKm;

  ChurchModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.denomination,
    required this.areaAr,
    required this.areaEn,
    required this.addressAr,
    required this.addressEn,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.isHistoric,
    required this.hasMiracles,
    required this.miraclesAr,
    required this.miraclesEn,
    required this.massTimes,
    required this.images,
    required this.rating,
    this.distanceKm,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String area(bool isArabic) => isArabic ? areaAr : areaEn;
  String address(bool isArabic) => isArabic ? addressAr : addressEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
  String miracles(bool isArabic) => isArabic ? miraclesAr : miraclesEn;

  String get denominationColor {
    switch (denomination) {
      case 'orthodox':
        return '#1A3A6B';
      case 'catholic':
        return '#6B1A1A';
      case 'evangelical':
        return '#1A6B2E';
      default:
        return '#1A3A6B';
    }
  }

  factory ChurchModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChurchModel(
      id: doc.id,
      nameAr: data['name_ar'] ?? '',
      nameEn: data['name_en'] ?? '',
      denomination: data['denomination'] ?? 'orthodox',
      areaAr: data['area_ar'] ?? '',
      areaEn: data['area_en'] ?? '',
      addressAr: data['address_ar'] ?? '',
      addressEn: data['address_en'] ?? '',
      phone: data['phone'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      descriptionAr: data['description_ar'] ?? '',
      descriptionEn: data['description_en'] ?? '',
      isHistoric: data['is_historic'] ?? false,
      hasMiracles: data['has_miracles'] ?? false,
      miraclesAr: data['miracles_ar'] ?? '',
      miraclesEn: data['miracles_en'] ?? '',
      massTimes: List<String>.from(data['mass_times'] ?? []),
      images: List<String>.from(data['images'] ?? []),
      rating: (data['rating'] ?? 4.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name_ar': nameAr,
        'name_en': nameEn,
        'denomination': denomination,
        'area_ar': areaAr,
        'area_en': areaEn,
        'address_ar': addressAr,
        'address_en': addressEn,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
        'description_ar': descriptionAr,
        'description_en': descriptionEn,
        'is_historic': isHistoric,
        'has_miracles': hasMiracles,
        'miracles_ar': miraclesAr,
        'miracles_en': miraclesEn,
        'mass_times': massTimes,
        'images': images,
        'rating': rating,
      };
}
