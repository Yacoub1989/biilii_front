import 'ad_model.dart';
import 'search_parse_model.dart';

class SmartSearchResponseModel {
  final SearchParseModel parsed;
  final List<AdModel> results;

  SmartSearchResponseModel({
    required this.parsed,
    required this.results,
  });

  factory SmartSearchResponseModel.fromJson(Map<String, dynamic> json) {
    return SmartSearchResponseModel(
      parsed: SearchParseModel.fromJson(json['parsed'] ?? {}),
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) => AdModel.fromJson(e))
          .toList(),
    );
  }
}