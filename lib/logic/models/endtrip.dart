class EndTripResponse {
  final String? message;
  final EndTripData? data;

  EndTripResponse({
    this.message,
    this.data,
  });

  factory EndTripResponse.fromJson(Map<String, dynamic> json) {
    return EndTripResponse(
      message: json['message'],
      data: json['data'] != null
          ? EndTripData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class EndTripData {
  final String? subId;
  final String? subTotalCash;
  final num? subRemainingBottled;
  final num? subReturnedBottled;
  final String? vehicleLoadInfoId;
  final String? createdBy;
  final String? createdAt;

  EndTripData({
    this.subId,
    this.subTotalCash,
    this.subRemainingBottled,
    this.subReturnedBottled,
    this.vehicleLoadInfoId,
    this.createdBy,
    this.createdAt,
  });

  factory EndTripData.fromJson(Map<String, dynamic> json) {
    return EndTripData(
      subId: json['sub_id'],
      subTotalCash: json['sub_total_cash'],
      subRemainingBottled: json['sub_remaining_bottled'],
      subReturnedBottled: json['sub_returned_bottled'],
      vehicleLoadInfoId: json['vehicle_load_info_id'],
      createdBy: json['created_by'],
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sub_id': subId,
      'sub_total_cash': subTotalCash,
      'sub_remaining_bottled': subRemainingBottled,
      'sub_returned_bottled': subReturnedBottled,
      'vehicle_load_info_id': vehicleLoadInfoId,
      'created_by': createdBy,
      'createdAt': createdAt,
    };
  }
}
