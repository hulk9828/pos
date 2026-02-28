class HomeScreenResponse {
  final String? vehicleLoadInfoId;
  final String? driverId;
  final List<CustomerIds>? customerIds;
  final List<BottleQuantities>? bottleQuantities;
  final String? shift;
  final String? status;
  final String? reason;
  final String? createdAt;
  final String? updatedAt;
  final dynamic bottleId;
  final Driver? driver;
  final num? totalCustomers;
  final List<DeliveredCustomers>? deliveredCustomers;
  final List<TotalReturns>? totalReturns;
  final List<FinancialOverview>? financialOverview;
  final VehicleInventorySummary? vehicleInventorySummary;
  final List<CustomerReturn>? returns; // Added returns field

  HomeScreenResponse(
      {this.vehicleLoadInfoId,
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
      this.totalCustomers,
      this.deliveredCustomers,
      this.totalReturns,
      this.financialOverview,
      this.vehicleInventorySummary,
      this.returns});

  HomeScreenResponse.fromJson(Map<String, dynamic> json)
      : vehicleLoadInfoId = json['vehicle_load_info_id'] as String?,
        driverId = json['driver_id'] as String?,
        customerIds = (json['customer_ids'] as List?)
            ?.map(
                (dynamic e) => CustomerIds.fromJson(e as Map<String, dynamic>))
            .toList(),
        bottleQuantities = (json['bottle_quantities'] as List?)
            ?.map((dynamic e) =>
                BottleQuantities.fromJson(e as Map<String, dynamic>))
            .toList(),
        shift = json['shift'] as String?,
        status = json['status'] as String?,
        reason = json['reason'] as String?,
        createdAt = json['createdAt'] as String?,
        updatedAt = json['updatedAt'] as String?,
        bottleId = json['bottle_id'],
        driver = (json['driver'] as Map<String, dynamic>?) != null
            ? Driver.fromJson(json['driver'] as Map<String, dynamic>)
            : null,
        totalCustomers = json['total_customers'] as num?,
        deliveredCustomers = (json['delivered_customers'] as List?)
            ?.map((dynamic e) =>
                DeliveredCustomers.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalReturns = (json['total_returns'] as List?)
            ?.map(
                (dynamic e) => TotalReturns.fromJson(e as Map<String, dynamic>))
            .toList(),
        financialOverview = (json['financial_overview'] as List?)
            ?.map((dynamic e) =>
                FinancialOverview.fromJson(e as Map<String, dynamic>))
            .toList(),
        vehicleInventorySummary =
            (json['vehicle_inventory_summary'] as Map<String, dynamic>?) != null
                ? VehicleInventorySummary.fromJson(
                    json['vehicle_inventory_summary'] as Map<String, dynamic>)
                : null,
        returns = (json['returns'] as List?)
            ?.map((dynamic e) =>
                CustomerReturn.fromJson(e as Map<String, dynamic>))
            .toList();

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
        'total_customers': totalCustomers,
        'delivered_customers':
            deliveredCustomers?.map((e) => e.toJson()).toList(),
        'total_returns': totalReturns?.map((e) => e.toJson()).toList(),
        'financial_overview':
            financialOverview?.map((e) => e.toJson()).toList(),
        'vehicle_inventory_summary': vehicleInventorySummary?.toJson(),
        'returns': returns?.map((e) => e.toJson()).toList(),
      };
}

class CustomerReturn {
  final String? customerId;
  final String? customerName;
  final List<ReturnItem>? returns;

  CustomerReturn({
    this.customerId,
    this.customerName,
    this.returns,
  });

  CustomerReturn.fromJson(Map<String, dynamic> json)
      : customerId = json['customer_id'] as String?,
        customerName = json['customer_name'] as String?,
        returns = (json['returns'] as List?)
            ?.map((dynamic e) => ReturnItem.fromJson(e as Map<String, dynamic>))
            .toList();

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'customer_name': customerName,
        'returns': returns?.map((e) => e.toJson()).toList(),
      };
}

class CustomerIds {
  final String? customerId;
  final String? customerName; // Changed to String? to match JSON structure
  final String? customer_code; // Changed to String? to match JSON structure
  final List<dynamic>? returns; // Added to accommodate the "returns" array
  final List<dynamic>? coupons;
  final num? pendingAmount;

  CustomerIds(
      {this.customerId,
      this.customerName,
      this.customer_code,
      this.returns,
      this.coupons,
      this.pendingAmount});

  CustomerIds.fromJson(Map<String, dynamic> json)
      : customerId = json['customer_id'] as String?,
        customerName = json['customer_name'] as String?,
        // Adjusted to directly map to string
        customer_code = json['customer_code'] as String?,
        // Adjusted to directly map to string
        returns = json['returns'] as List<dynamic>?,
        // Mapping the returns array
        coupons = json['coupons'] as List<dynamic>?,
        pendingAmount = json['pending_amount'];

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'customer_name': customerName,
        'customer_code': customer_code,
        'returns': returns,
        'coupons': coupons,
        'pending_amount': pendingAmount
      };
}

class BottleQuantities {
  final String? bottleId;
  final String? bottleName;
  final String? bottleMrp;
  final String? bottleRate;
  final num? quantity;
  final num? sort_order; // Must be int

  BottleQuantities({
    this.bottleId,
    this.bottleName,
    this.bottleMrp,
    this.bottleRate,
    this.quantity,
    this.sort_order,
  });

  factory BottleQuantities.fromJson(Map<String, dynamic> json) {
    return BottleQuantities(
      bottleId: json['bottle_id'] as String?,
      bottleName: json['bottle_name'] as String?,
      bottleMrp: json['bottle_mrp'] as String?,
      bottleRate: json['bottle_rate'] as String?,
      quantity: _parseInt(json['quantity']),
      sort_order: _parseInt(json['sort_order']), // <-- Force int
    );
  }

  Map<String, dynamic> toJson() => {
        'bottle_id': bottleId,
        'bottle_name': bottleName,
        'bottle_mrp': bottleMrp,
        'bottle_rate': bottleRate,
        'quantity': quantity,
        'sort_order': sort_order,
      };
}

// Helper to safely parse int from any type
num? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is num) return value.toInt();
  if (value is String) return num.tryParse(value);
  return null;
}

class Driver {
  final String? driverId;
  final String? driverName;
  final String? vehicleId;

  Driver({
    this.driverId,
    this.driverName,
    this.vehicleId,
  });

  Driver.fromJson(Map<String, dynamic> json)
      : driverId = json['driver_id'] as String?,
        driverName = json['driver_name'] as String?,
        vehicleId = json['vehicle_id'] as String?;

  Map<String, dynamic> toJson() => {
        'driver_id': driverId,
        'driver_name': driverName,
        'vehicle_id': vehicleId,
      };
}

class DeliveredCustomers {
  final String? customerId;
  final String? customerName;
  final List<DeliveredCustomerBottles>? bottles;

  DeliveredCustomers({
    this.customerId,
    this.customerName,
    this.bottles,
  });

  DeliveredCustomers.fromJson(Map<String, dynamic> json)
      : customerId = json['customer_id'] as String?,
        customerName = json['customer_name'] as String?,
        bottles = (json['bottles'] as List?)
            ?.map((dynamic e) =>
                DeliveredCustomerBottles.fromJson(e as Map<String, dynamic>))
            .toList();

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'customer_name': customerName,
        'bottles': bottles?.map((e) => e.toJson()).toList(),
      };
}

class DeliveredCustomerBottles {
  final String? bottleId;
  final num? quantity;

  DeliveredCustomerBottles({
    this.bottleId,
    this.quantity,
  });

  DeliveredCustomerBottles.fromJson(Map<String, dynamic> json)
      : bottleId = json['bottle_id'] as String?,
        quantity = json['quantity'] as num?;

  Map<String, dynamic> toJson() => {
        'bottle_id': bottleId,
        'quantity': quantity,
      };
}

class TotalReturns {
  final String? bottleId;
  final String? bottleName;
  final num? quantity;

  TotalReturns({
    this.bottleId,
    this.bottleName,
    this.quantity,
  });

  TotalReturns.fromJson(Map<String, dynamic> json)
      : bottleId = json['bottle_id'] as String?,
        bottleName = json['bottle_name'] as String?,
        quantity = json['quantity'] as num?;

  Map<String, dynamic> toJson() => {
        'bottle_id': bottleId,
        'bottle_name': bottleName,
        'quantity': quantity,
      };
}

class FinancialOverview {
  final String? paymentMode;
  final num? amount;

  FinancialOverview({
    this.paymentMode,
    this.amount,
  });

  FinancialOverview.fromJson(Map<String, dynamic> json)
      : paymentMode = json['payment_mode'] as String?,
        amount = json['amount'] as num?;

  Map<String, dynamic> toJson() => {
        'payment_mode': paymentMode,
        'amount': amount,
      };
}

class VehicleInventorySummary {
  final num? totalUnits;
  final num? totalSalesUnits;
  final List<BottleInVehicleSummary>? bottlesInv;
  final num? totalSales;
  final List<BottleSummary>? bottles;

  VehicleInventorySummary({
    this.totalUnits,
    this.totalSalesUnits,
    this.bottlesInv,
    this.totalSales,
    this.bottles,
  });

  VehicleInventorySummary.fromJson(Map<String, dynamic> json)
      : totalUnits = json['total_units'] as num?,
        totalSalesUnits = json['total_sales_unit'] as num?,
        bottlesInv = (json['bottle_in_vehicle'] as List?)
            ?.map((dynamic e) =>
                BottleInVehicleSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalSales = json['total_sales'] as num?,
        bottles = (json['bottles'] as List?)
            ?.map((dynamic e) =>
                BottleSummary.fromJson(e as Map<String, dynamic>))
            .toList();

  Map<String, dynamic> toJson() => {
        'total_units': totalUnits,
        'total_sales_unit': totalSalesUnits,
        'bottle_in_vehicle': bottlesInv,
        'total_sales': totalSales,
        'bottles': bottles?.map((e) => e.toJson()).toList(),
      };
}

class BottleSummary {
  final String? bottleName;
  final num? units;
  final num? value;

  BottleSummary({
    this.bottleName,
    this.units,
    this.value,
  });

  BottleSummary.fromJson(Map<String, dynamic> json)
      : bottleName = json['bottle_name'] as String?,
        units = json['units'] as num?,
        value = json['value'] as num?;

  Map<String, dynamic> toJson() => {
        'bottle_name': bottleName,
        'units': units,
        'value': value,
      };
}

class BottleInVehicleSummary {
  final String? bottleName;
  final num? units;
  final num? sort_order;
  final String? value;

  BottleInVehicleSummary({
    this.bottleName,
    this.units,
    this.sort_order,
    this.value,
  });

  BottleInVehicleSummary.fromJson(Map<String, dynamic> json)
      : bottleName = json['bottle_name'] as String?,
        units = json['units'] as num?,
        sort_order = json['sort_order'] as num?,
        value = json['bottle_rate'] as String?;

  Map<String, dynamic> toJson() => {
        'bottle_name': bottleName,
        'units': units,
        'sort_order': sort_order,
        'value': value,
      };
}

class ReturnItem {
  final String? bottleId;
  final String? bottleName;
  final num? quantity;

  ReturnItem({
    this.bottleId,
    this.bottleName,
    this.quantity,
  });

  ReturnItem.fromJson(Map<String, dynamic> json)
      : bottleId = json['bottle_id'] as String?,
        bottleName = json['bottle_name'] as String?,
        quantity = json['quantity'] as num?;

  Map<String, dynamic> toJson() => {
        'bottle_id': bottleId,
        'bottle_name': bottleName,
        'quantity': quantity,
      };
}
