class AdImageModel {
  final int id;
  final String imageUrl;
  final int sortOrder;
  final bool isCover;

  AdImageModel({
    required this.id,
    required this.imageUrl,
    required this.sortOrder,
    required this.isCover,
  });

  factory AdImageModel.fromJson(Map<String, dynamic> json) {
    return AdImageModel(
      id: json['id'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      sortOrder: json['sortOrder'] ?? 0,
      isCover: json['isCover'] ?? false,
    );
  }
}