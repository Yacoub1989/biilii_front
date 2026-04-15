import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/ad_model.dart';
import '../services/ad_service.dart';
import '../models/search_parse_model.dart';

class AdProvider extends ChangeNotifier {
  final AdService _adService = AdService();

  bool loading = false;
  List<AdModel> ads = [];
  List<AdModel> myAds = [];
  AdModel? selectedAd;
  SearchParseModel? parsedSearch;
  String? errorMessage;
  String? createAdErrorMessage;

  String searchText = '';
  bool isListening = false;

  String _formatError(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final path = error.requestOptions.path;
      final data = error.response?.data;

      String? details;
      if (data is Map<String, dynamic>) {
        details = data['message']?.toString() ??
            data['error']?.toString() ??
            data['details']?.toString();
      } else if (data != null) {
        details = data.toString();
      }

      final statusText = status == null ? 'sans code HTTP' : 'HTTP $status';
      if (details != null && details.trim().isNotEmpty) {
        return '$statusText sur $path: $details';
      }
      return '$statusText sur $path';
    }

    return error.toString();
  }


  Future<void> loadAdDetail(int id) async {
    try {
      loading = true;
      errorMessage = null;
      notifyListeners();

      selectedAd = await _adService.getAdById(id);
    } catch (e) {
      errorMessage = _formatError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyAds() async {
    try {
      loading = true;
      errorMessage = null;
      notifyListeners();

      myAds = await _adService.getMyAds();
    } catch (e) {
      myAds = [];
      errorMessage = _formatError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> createAd({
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
    List<File> images = const [],
  }) async {
    try {
      loading = true;
      createAdErrorMessage = null;
      notifyListeners();

      final ad = await _adService.createAd(
        categoryId: categoryId,
        cityId: cityId,
        title: title,
        description: description,
        price: price,
        brand: brand,
        model: model,
        conditionState: conditionState,
        district: district,
        phoneContact: phoneContact,
        whatsappContact: whatsappContact,
        voiceQueryText: voiceQueryText,
      );

      for (int i = 0; i < images.length; i++) {
        await _adService.uploadImage(
          adId: ad.id,
          file: images[i],
          sortOrder: i,
          isCover: i == 0,
        );
      }

      return true;
    } catch (e) {
      final formattedError = _formatError(e);
      createAdErrorMessage = formattedError.contains('/images')
          ? 'Annonce créée, mais l\'upload de la photo a échoué: $formattedError'
          : formattedError;
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateAd({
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
    try {
      loading = true;
      notifyListeners();

      await _adService.updateAd(
        adId: adId,
        categoryId: categoryId,
        cityId: cityId,
        title: title,
        description: description,
        price: price,
        brand: brand,
        model: model,
        conditionState: conditionState,
        district: district,
        phoneContact: phoneContact,
        whatsappContact: whatsappContact,
        voiceQueryText: voiceQueryText,
      );

      return true;
    } catch (e) {
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> removeAd(int adId) async {
    await _adService.deleteAd(adId);
    await loadMyAds();
  }

  Future<void> search({
  String? keyword,
  int? categoryId,
  int? cityId,
  num? minPrice,
  num? maxPrice,
}) async {
  try {
    loading = true;
    errorMessage = null;
    searchText = keyword ?? '';
    notifyListeners();

    ads = await _adService.searchAds(
      keyword: keyword,
      categoryId: categoryId,
      cityId: cityId,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  } catch (e) {
    ads = [];
    errorMessage = _formatError(e);
  } finally {
    loading = false;
    notifyListeners();
  }
}


Future<void> smartSearch(String query) async {
  try {
    loading = true;
    errorMessage = null;
    searchText = query;
    notifyListeners();

    final response = await _adService.smartSearch(query);
    parsedSearch = response.parsed;
    ads = response.results;
  } catch (e) {
    ads = [];
    errorMessage = _formatError(e);
  } finally {
    loading = false;
    notifyListeners();
  }
}

Future<void> loadPublicAds() async {
  try {
    loading = true;
    parsedSearch = null;
    errorMessage = null;
    notifyListeners();

    ads = await _adService.getPublicAds();
  } catch (e) {
    ads = [];
    errorMessage = _formatError(e);
  } finally {
    loading = false;
    notifyListeners();
  }
}

}
