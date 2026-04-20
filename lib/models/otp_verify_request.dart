class OtpVerifyRequest {
  final String phone;
  final String code;

  OtpVerifyRequest({
    required this.phone,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'code': code,
    };
  }
}