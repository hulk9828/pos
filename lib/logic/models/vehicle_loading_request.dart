class VehicleLoadingRequestResponse {
  final int? total;
  final List<VehicleList>? data;

  VehicleLoadingRequestResponse({
    this.total,
    this.data,
  });

  VehicleLoadingRequestResponse.fromJson(Map<String, dynamic> json)
      : total = json['total'] as int?,
        data = (json['data'] as List?)
            ?.map((dynamic e) => VehicleList.fromJson(e as Map<String, dynamic>))
            .toList();

  Map<String, dynamic> toJson() => {
        'total': total,
        'data': data?.map((e) => e.toJson()).toList(),
      };
}

class VehicleList {
  final String? vehicleLoadInfoId;
  final String? driverId;
  final List<CustomerId>? customerIds; // Added for customer_ids
  final List<BottleQuantity>? bottleQuantities;
  final String? shift;
  final String? status;
  final String? reason; // Added for reason field
  final String? createdAt;
  final String? updatedAt;
  final dynamic bottleId;
  final Driver? driver;

  VehicleList({
    this.vehicleLoadInfoId,
    this.driverId,
    this.customerIds,
    this.bottleQuantities,
    this.shift,
    this.status,
    this.reason,
    this.createdAt,
    this.updatedAt,
    this.bottleId,
    this.driver,
  });

  VehicleList.fromJson(Map<String, dynamic> json)
      : vehicleLoadInfoId = json['vehicle_load_info_id'] as String?,
        driverId = json['driver_id'] as String?,
        customerIds = (json['customer_ids'] as List?)
            ?.map((dynamic e) => CustomerId.fromJson(e as Map<String, dynamic>))
            .toList(),
        bottleQuantities = (json['bottle_quantities'] as List?)
            ?.map((dynamic e) => BottleQuantity.fromJson(e as Map<String, dynamic>))
            .toList(),
        shift = json['shift'] as String?,
        status = json['status'] as String?,
        reason = json['reason'] as String?,
        createdAt = json['createdAt'] as String?,
        updatedAt = json['updatedAt'] as String?,
        bottleId = json['bottle_id'],
        driver = (json['driver'] as Map<String, dynamic>?) != null
            ? Driver.fromJson(json['driver'] as Map<String, dynamic>)
            : null;

  Map<String, dynamic> toJson() => {
        'vehicle_load_info_id': vehicleLoadInfoId,
        'driver_id': driverId,
        'customer_ids': customerIds?.map((e) => e.toJson()).toList(),
        'bottle_quantities': bottleQuantities?.map((e) => e.toJson()).toList(),
        'shift': shift,
        'status': status,
        'reason': reason,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'bottle_id': bottleId,
        'driver': driver?.toJson(),
      };
}

class CustomerId {
  final String? customerId;
  final Customer? customer;

  CustomerId({
    this.customerId,
  this.customer,
  });

  CustomerId.fromJson(Map<String, dynamic> json)
      : customerId = json['customer_id'] as String?,
        customer = (json['customer'] as Map<String, dynamic>?) != null
            ? Customer.fromJson(json['customer'] as Map<String, dynamic>)
            : null;

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'customer': customer?.toJson(),
      };
}

class Customer {
  final String? customerId;
  final String? name;

  Customer({
    this.customerId,
    this.name,
  });

  Customer.fromJson(Map<String, dynamic> json)
      : customerId = json['customer_id'] as String?,
        name = json['name'] as String?;

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'name': name,
      };
}

class BottleQuantity {
  final String? bottleId;
  final int? quantity;
  final Bottle? bottle;

  BottleQuantity({
    this.bottleId,
    this.quantity,
    this.bottle,
  });

  BottleQuantity.fromJson(Map<String, dynamic> json)
      : bottleId = json['bottle_id'] as String?,
        quantity = json['quantity'] as int?,
        bottle = (json['bottle'] as Map<String, dynamic>?) != null
            ? Bottle.fromJson(json['bottle'] as Map<String, dynamic>)
            : null;

  Map<String, dynamic> toJson() => {
        'bottle_id': bottleId,
        'quantity': quantity,
        'bottle': bottle?.toJson(),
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
        'bottle_id': bottleId,
        'bottle_name': bottleName,
        'bottle_mrp': bottleMrp,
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
        'driver_id': driverId,
        'driver_name': driverName,
      };
}