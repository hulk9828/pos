class NearestCustomerListResponse {
  final bool? success;
  final String? driverId;
  final num? count;
  final List<CustomerList>? data;

  NearestCustomerListResponse({
    this.success,
    this.driverId,
    this.count,
    this.data,
  });

  NearestCustomerListResponse.fromJson(Map<String, dynamic> json)
      : success = json['success'] as bool?,
        driverId = json['driverId'] as String?,
        count = json['count'] as num?,
        data = (json['data'] as List?)?.map((dynamic e) => CustomerList.fromJson(e as Map<String,dynamic>)).toList();

  Map<String, dynamic> toJson() => {
    'success' : success,
    'driverId' : driverId,
    'count' : count,
    'data' : data?.map((e) => e.toJson()).toList()
  };
}

class CustomerList {
  final String? id;
  final String? name;
  final dynamic city;
  final String? mobile;
  final String? customerCode;
  final num? serialNumber;
  final dynamic customerFullAddress;
  final dynamic customerArea;
  final dynamic customerCompany;
  final dynamic contactPersonName;
  final dynamic contactPersonMobile;
  final num? customerClosingBalance;
  final num? customerPendingBottles;
  final num? customerCoupons;
  final num? distanceKm;
  final String? deliveryStatus;

  CustomerList({
    this.id,
    this.name,
    this.city,
    this.mobile,
    this.customerCode,
    this.serialNumber,
    this.customerFullAddress,
    this.customerArea,
    this.customerCompany,
    this.contactPersonName,
    this.contactPersonMobile,
    this.customerClosingBalance,
    this.customerPendingBottles,
    this.customerCoupons,
    this.distanceKm,
    this.deliveryStatus,
  });

  CustomerList.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String?,
        name = json['name'] as String?,
        city = json['city'],
        mobile = json['mobile'] as String?,
        customerCode = json['customer_code'] as String?,
        serialNumber = json['serial_number'] as num?,
        customerFullAddress = json['customer_full_address'],
        customerArea = json['customer_area'],
        customerCompany = json['customer_company'],
        contactPersonName = json['contact_person_name'],
        contactPersonMobile = json['contact_person_mobile'],
        customerClosingBalance = json['customer_closing_balance'] as num?,
        customerPendingBottles = json['customer_pending_bottles'] as num?,
        customerCoupons = json['customer_coupons'] as num?,
        distanceKm = json['distanceKm'] as num?,
        deliveryStatus = json['deliveryStatus'] as String?;

  Map<String, dynamic> toJson() => {
    'id' : id,
    'name' : name,
    'city' : city,
    'mobile' : mobile,
    'customer_code' : customerCode,
    'serial_number' : serialNumber,
    'customer_full_address' : customerFullAddress,
    'customer_area' : customerArea,
    'customer_company' : customerCompany,
    'contact_person_name' : contactPersonName,
    'contact_person_mobile' : contactPersonMobile,
    'customer_closing_balance' : customerClosingBalance,
    'customer_pending_bottles' : customerPendingBottles,
    'customer_coupons' : customerCoupons,
    'distanceKm' : distanceKm,
    'deliveryStatus' : deliveryStatus
  };
}