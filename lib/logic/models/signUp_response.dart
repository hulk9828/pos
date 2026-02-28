class SignUpResponse {
  final int id;
  final String name;
  final String phone;

  SignUpResponse({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory SignUpResponse.fromJson(Map<String, dynamic> json) {
    return SignUpResponse(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
    );
  }
}
