class ChurchModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String denomination;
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
  final String wikipediaUrl;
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
    required this.wikipediaUrl,
    this.distanceKm,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String area(bool isArabic) => isArabic ? areaAr : areaEn;
  String address(bool isArabic) => isArabic ? addressAr : addressEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
  String miracles(bool isArabic) => isArabic ? miraclesAr : miraclesEn;
}
