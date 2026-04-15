class SearchParseModel {
  final String originalQuery;
  final String normalizedText;
  final int? categoryId;
  final String? categoryName;
  final int? cityId;
  final String? cityName;
  final String? district;
  final String? brand;
  final String? model;
  final num? minPrice;
  final num? maxPrice;
  final List<String> keywords;

  SearchParseModel({
    required this.originalQuery,
    required this.normalizedText,
    required this.categoryId,
    required this.categoryName,
    required this.cityId,
    required this.cityName,
    required this.district,
    required this.brand,
    required this.model,
    required this.minPrice,
    required this.maxPrice,
    required this.keywords,
  });

  factory SearchParseModel.fromJson(Map<String, dynamic> json) {
    return SearchParseModel(
      originalQuery: json['originalQuery'] ?? '',
      normalizedText: json['normalizedText'] ?? '',
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      cityId: json['cityId'],
      cityName: json['cityName'],
      district: json['district'],
      brand: json['brand'],
      model: json['model'],
      minPrice: json['minPrice'],
      maxPrice: json['maxPrice'],
      keywords: (json['keywords'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}