import 'dart:io';
import 'package:dio/dio.dart';
import '../core/network/dio_client.dart';
import '../models/ad_model.dart';
import '../models/smart_search_response_model.dart';

class AdService {
  final DioClient _dioClient = DioClient();

  Future<List<AdModel>> getPublicAds() async {
    final dio = await _dioClient.getDio();
    final response = await dio.get('/api/public/ads');

    return (response.data as List<dynamic>)
        .map((e) => AdModel.fromJson(e))
        .toList();
  }

  Future<AdModel> getAdById(int id) async {
    final dio = await _dioClient.getDio();
    final response = await dio.get('/api/public/ads/$id');
    return AdModel.fromJson(response.data);
  }

  Future<List<AdModel>> getMyAds() async {
    final dio = await _dioClient.getDio();
    final response = await dio.get('/api/ads/me');

    return (response.data as List<dynamic>)
        .map((e) => AdModel.fromJson(e))
        .toList();
  }

  Future<AdModel> createAd({
    required int categoryId,
    required int cityId,
    required String title,
    required String description,
    required num? price,
    String? brand,
    String? model,
    String? conditionState,
    String? district,
    String? phoneContact,
    String? whatsappContact,
    String? voiceQueryText,
  }) async {
    final dio = await _dioClient.getDio();

    final response = await dio.post(
      '/api/ads',
      data: {
        'categoryId': categoryId,
        'cityId': cityId,
        'title': title,
        'description': description,
        'price': price,
        'brand': brand,
        'model': model,
        'conditionState': conditionState,
        'district': district,
        'phoneContact': phoneContact,
        'whatsappContact': whatsappContact,
        'voiceQueryText': voiceQueryText,
      },
    );

    return AdModel.fromJson(response.data);
  }

  Future<AdModel> updateAd({
    required int adId,
    required int categoryId,
    required int cityId,
    required String title,
    required String description,
    required num? price,
    String? brand,
    String? model,
    String? conditionState,
    String? district,
    String? phoneContact,
    String? whatsappContact,
    String? voiceQueryText,
  }) async {
    final dio = await _dioClient.getDio();

    final response = await dio.put(
      '/api/ads/$adId',
      data: {
        'categoryId': categoryId,
        'cityId': cityId,
        'title': title,
        'description': description,
        'price': price,
        'brand': brand,
        'model': model,
        'conditionState': conditionState,
        'district': district,
        'phoneContact': phoneContact,
        'whatsappContact': whatsappContact,
        'voiceQueryText': voiceQueryText,
      },
    );

    return AdModel.fromJson(response.data);
  }

  Future<void> deleteAd(int adId) async {
    final dio = await _dioClient.getDio();
    await dio.delete('/api/ads/$adId');
  }

/*  Future<void> uploadImage({
    required int adId,
    required File file,
    int sortOrder = 0,
    bool isCover = false,
  }) async {
    final dio = await _dioClient.getDio();

    final fileName = file.path.split('/').last;

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
      'sortOrder': sortOrder.toString(),
      'isCover': isCover.toString(),
    });

    await dio.post(
      '/api/ads/$adId/images',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }

  */

  Future<void> uploadImage({
  required int adId,
  required File file,
  int sortOrder = 0,
  bool isCover = false,
}) async {
  final dio = await _dioClient.getDio();
  final fileName = file.path.split('/').last;

  final formData = FormData.fromMap({
    'file': await MultipartFile.fromFile(
      file.path,
      filename: fileName,
    ),
    'sortOrder': sortOrder,
    'isCover': isCover,
  });

  await dio.post(
    '/ads/$adId/images',
    data: formData,
    options: Options(
      contentType: 'multipart/form-data',
    ),
  );
}

  Future<List<AdModel>> searchAds({
  String? keyword,
  int? categoryId,
  int? cityId,
  num? minPrice,
  num? maxPrice,
}) async {
  final dio = await _dioClient.getDio();

  final response = await dio.get(
    '/api/public/ads',
    queryParameters: {
      if (keyword != null && keyword.trim().isNotEmpty) 'keyword': keyword.trim(),
      if (categoryId != null) 'categoryId': categoryId,
      if (cityId != null) 'cityId': cityId,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
    },
  );

  return (response.data as List<dynamic>)
      .map((e) => AdModel.fromJson(e))
      .toList();
}

Future<SmartSearchResponseModel> smartSearch(String query) async {
  final dio = await _dioClient.getDio();

  final response = await dio.post(
    '/api/search/smart',
    data: {
      'query': query,
    },
  );

  return SmartSearchResponseModel.fromJson(response.data);
}

  Future<void> requestOtp(String phone) async {

    final dio = await _dioClient.getDio();
    await dio.post(
      '/api/auth/request-otp',
      data: {
        'phone': phone,
      },
    );
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    final dio = await _dioClient.getDio();
    final response = await dio.post(
      '/api/auth/verify-otp',
      data: {
        'phone': phone,
        'code': code,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

}