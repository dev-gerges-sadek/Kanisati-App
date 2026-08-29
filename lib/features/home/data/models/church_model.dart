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

  final String website;
  final String facebookUrl;
  final String instagramUrl;
  final String email;
  final String dataSource;
  final List<String> searchKeywords;
  final DateTime? updatedAt;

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
    this.website = '',
    this.facebookUrl = '',
    this.instagramUrl = '',
    this.email = '',
    this.dataSource = 'verified',
    this.searchKeywords = const [],
    this.updatedAt,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String area(bool isArabic) => isArabic ? areaAr : areaEn;
  String address(bool isArabic) => isArabic ? addressAr : addressEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
  String miracles(bool isArabic) => isArabic ? miraclesAr : miraclesEn;

  bool get isVerified => dataSource == 'verified';

  factory ChurchModel.fromMap(Map<String, dynamic> map, String id) {
    double d(dynamic v) => (v as num?)?.toDouble() ?? 0.0;
    List<String> ls(dynamic v) =>
        (v as List?)?.map((e) => e.toString()).toList() ?? const [];

    DateTime? ts(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      try {
        return (v as dynamic).toDate() as DateTime;
      } catch (_) {
        return DateTime.tryParse(v.toString());
      }
    }

    return ChurchModel(
      id: id,
      nameAr: map['nameAr'] ?? '',
      nameEn: map['nameEn'] ?? '',
      denomination: map['denomination'] ?? 'orthodox',
      areaAr: map['areaAr'] ?? '',
      areaEn: map['areaEn'] ?? '',
      addressAr: map['addressAr'] ?? '',
      addressEn: map['addressEn'] ?? '',
      phone: map['phone'] ?? '',
      latitude: d(map['latitude']),
      longitude: d(map['longitude']),
      descriptionAr: map['descriptionAr'] ?? '',
      descriptionEn: map['descriptionEn'] ?? '',
      isHistoric: map['isHistoric'] ?? false,
      hasMiracles: map['hasMiracles'] ?? false,
      miraclesAr: map['miraclesAr'] ?? '',
      miraclesEn: map['miraclesEn'] ?? '',
      massTimes: ls(map['massTimes']),
      images: ls(map['images']),
      rating: d(map['rating']),
      wikipediaUrl: map['wikipediaUrl'] ?? '',
      website: map['website'] ?? '',
      facebookUrl: map['facebookUrl'] ?? '',
      instagramUrl: map['instagramUrl'] ?? '',
      email: map['email'] ?? '',
      dataSource: map['dataSource'] ?? 'verified',
      searchKeywords: ls(map['searchKeywords']),
      updatedAt: ts(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'nameAr': nameAr,
        'nameEn': nameEn,
        'denomination': denomination,
        'areaAr': areaAr,
        'areaEn': areaEn,
        'addressAr': addressAr,
        'addressEn': addressEn,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
        'descriptionAr': descriptionAr,
        'descriptionEn': descriptionEn,
        'isHistoric': isHistoric,
        'hasMiracles': hasMiracles,
        'miraclesAr': miraclesAr,
        'miraclesEn': miraclesEn,
        'massTimes': massTimes,
        'images': images,
        'rating': rating,
        'wikipediaUrl': wikipediaUrl,
        'website': website,
        'facebookUrl': facebookUrl,
        'instagramUrl': instagramUrl,
        'email': email,
        'dataSource': dataSource,
        'searchKeywords': searchKeywords,
        'updatedAt': updatedAt?.toIso8601String(),
      };
}
