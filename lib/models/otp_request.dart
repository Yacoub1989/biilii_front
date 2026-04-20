class OtpRequest {
  final String phone;

  OtpRequest({required this.phone});

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
    };
  }
}