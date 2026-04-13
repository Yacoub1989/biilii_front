import '../core/constants/app_constants.dart';
import 'ad_image_model.dart';

class AdModel {
  final int id;
  final String title;
  final String description;
  final num? price;
  final String currency;
  final String brand;
  final String model;
  final String conditionState;
  final String district;
  final String phoneContact;
  final String whatsappContact;
  final String status;
  final bool isFeatured;
  final int viewsCount;
  final int favoritesCount;
  final String categoryName;
  final String cityName;
  final int userId;
  final String userFullName;
  final String createdAt;
  final List<AdImageModel> images;

  AdModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.brand,
    required this.model,
    required this.conditionState,
    required this.district,
    required this.phoneContact,
    required this.whatsappContact,
    required this.status,
    required this.isFeatured,
    required this.viewsCount,
    required this.favoritesCount,
    required this.categoryName,
    required this.cityName,
    required this.userId,
    required this.userFullName,
    required this.createdAt,
    required this.images,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) {
    return AdModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: json['price'],
      currency: json['currency'] ?? 'MRU',
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      conditionState: json['conditionState'] ?? '',
      district: json['district'] ?? '',
      phoneContact: json['phoneContact'] ?? '',
      whatsappContact: json['whatsappContact'] ?? '',
      status: json['status'] ?? '',
      isFeatured: json['isFeatured'] ?? false,
      viewsCount: json['viewsCount'] ?? 0,
      favoritesCount: json['favoritesCount'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      cityName: json['cityName'] ?? '',
      userId: json['userId'] ?? 0,
      userFullName: json['userFullName'] ?? '',
      createdAt: json['createdAt'] ?? '',
      images: (json['images'] as List<dynamic>? ?? [])
          .map((e) => AdImageModel.fromJson(e))
          .toList(),
    );
  }

  String? get coverImageUrl {
    if (images.isEmpty) return null;
    final cover = images.where((e) => e.isCover).toList();
    final image = cover.isNotEmpty ? cover.first : images.first;
    if (image.imageUrl.startsWith('http')) return image.imageUrl;
    return '${AppConstants.baseUrl}${image.imageUrl}';
  }
}