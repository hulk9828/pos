class SignInResponse {
  final String? message;
  final String? token;
  final Driver? driver;

  SignInResponse({
    this.message,
    this.token,
    this.driver,
  });

  SignInResponse.fromJson(Map<String, dynamic> json)
      : message = json['message'] as String?,
        token = json['token'] as String?,
        driver = (json['driver'] as Map<String, dynamic>?) != null
            ? Driver.fromJson(json['driver'] as Map<String, dynamic>)
            : null;

  Map<String, dynamic> toJson() =>
      {'message': message, 'token': token, 'driver': driver?.toJson()};
}

class Driver {
  final String? driverId;
  final String? vehicle_load_info_id;
  final String? driverName;
  final String? driverEmail;

  Driver({
    this.vehicle_load_info_id,
    this.driverId,
    this.driverName,
    this.driverEmail,
  });

  Driver.fromJson(Map<String, dynamic> json)
      : driverId = json['driver_id'] as String?,
        vehicle_load_info_id = json['vehicle_load_info_id'] as String?,
        driverName = json['driver_name'] as String?,
        driverEmail = json['driver_email'] as String?;

  Map<String, dynamic> toJson() => {
        'driver_id': driverId,
        'vehicle_load_info_id': vehicle_load_info_id,
        'driver_name': driverName,
        'driver_email': driverEmail
      };
}
