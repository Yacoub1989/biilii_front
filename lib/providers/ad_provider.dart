import 'dart:io';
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

  String searchText = '';
  bool isListening = false;


  Future<void> loadAdDetail(int id) async {
    try {
      loading = true;
      notifyListeners();

      selectedAd = await _adService.getAdById(id);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyAds() async {
    try {
      loading = true;
      notifyListeners();

      myAds = await _adService.getMyAds();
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
    searchText = keyword ?? '';
    notifyListeners();

    ads = await _adService.searchAds(
      keyword: keyword,
      categoryId: categoryId,
      cityId: cityId,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  } finally {
    loading = false;
    notifyListeners();
  }
}


Future<void> smartSearch(String query) async {
  try {
    loading = true;
    searchText = query;
    notifyListeners();

    final response = await _adService.smartSearch(query);
    parsedSearch = response.parsed;
    ads = response.results;
  } finally {
    loading = false;
    notifyListeners();
  }
}

Future<void> loadPublicAds() async {
  try {
    loading = true;
    parsedSearch = null;
    notifyListeners();

    ads = await _adService.getPublicAds();
  } finally {
    loading = false;
    notifyListeners();
  }
}

}