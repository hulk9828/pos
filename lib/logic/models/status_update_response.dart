class StatusUpdateResponse {
  final String? vehicleLoadInfoId;
  final String? driverId;
  final List<BottleQuantities>? bottleQuantities;
  final String? shift;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final dynamic bottleId;
  final Driver? driver;

  StatusUpdateResponse({
    this.vehicleLoadInfoId,
    this.driverId,
    this.bottleQuantities,
    this.shift,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.bottleId,
    this.driver,
  });

  StatusUpdateResponse.fromJson(Map<String, dynamic> json)
      : vehicleLoadInfoId = json['vehicle_load_info_id'] as String?,
        driverId = json['driver_id'] as String?,
        bottleQuantities = (json['bottle_quantities'] as List?)?.map((dynamic e) => BottleQuantities.fromJson(e as Map<String,dynamic>)).toList(),
        shift = json['shift'] as String?,
        status = json['status'] as String?,
        createdAt = json['createdAt'] as String?,
        updatedAt = json['updatedAt'] as String?,
        bottleId = json['bottle_id'],
        driver = (json['driver'] as Map<String,dynamic>?) != null ? Driver.fromJson(json['driver'] as Map<String,dynamic>) : null;

  Map<String, dynamic> toJson() => {
    'vehicle_load_info_id' : vehicleLoadInfoId,
    'driver_id' : driverId,
    'bottle_quantities' : bottleQuantities?.map((e) => e.toJson()).toList(),
    'shift' : shift,
    'status' : status,
    'createdAt' : createdAt,
    'updatedAt' : updatedAt,
    'bottle_id' : bottleId,
    'driver' : driver?.toJson()
  };
}

class BottleQuantities {
  final String? bottleId;
  final int? quantity;
  final Bottle? bottle;

  BottleQuantities({
    this.bottleId,
    this.quantity,
    this.bottle,
  });

  BottleQuantities.fromJson(Map<String, dynamic> json)
      : bottleId = json['bottle_id'] as String?,
        quantity = json['quantity'] as int?,
        bottle = (json['bottle'] as Map<String,dynamic>?) != null ? Bottle.fromJson(json['bottle'] as Map<String,dynamic>) : null;

  Map<String, dynamic> toJson() => {
    'bottle_id' : bottleId,
    'quantity' : quantity,
    'bottle' : bottle?.toJson()
  };
}

class Bottle {
  final String? bottleId;
  final String? bottleName;
  final String? bottleMrp;

  Bottle({
    this.bottleId,
    this.bottleName,
    this.bottleMrp,
  });

  Bottle.fromJson(Map<String, dynamic> json)
      : bottleId = json['bottle_id'] as String?,
        bottleName = json['bottle_name'] as String?,
        bottleMrp = json['bottle_mrp'] as String?;

  Map<String, dynamic> toJson() => {
    'bottle_id' : bottleId,
    'bottle_name' : bottleName,
    'bottle_mrp' : bottleMrp
  };
}

class Driver {
  final String? driverId;
  final String? driverName;

  Driver({
    this.driverId,
    this.driverName,
  });

  Driver.fromJson(Map<String, dynamic> json)
      : driverId = json['driver_id'] as String?,
        driverName = json['driver_name'] as String?;

  Map<String, dynamic> toJson() => {
    'driver_id' : driverId,
    'driver_name' : driverName
  };

}