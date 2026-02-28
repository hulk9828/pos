import 'package:delivery_person_app/logic/cubits/home_screen_cubit.dart';
import 'package:delivery_person_app/logic/models/home_screen_response.dart';
import 'package:delivery_person_app/logic/states/home_screen_state.dart';
import 'package:delivery_person_app/utils/constants.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'dart:developer' as developer;

class DeliveryFormPage extends StatefulWidget {
  String loadId = "";
  HomeScreenResponse? homeScreenResponse;
  DeliveryFormPage(
      {super.key, required this.loadId, required this.homeScreenResponse});

  @override
  State<DeliveryFormPage> createState() => _DeliveryFormPageState();
}

class _DeliveryFormPageState extends State<DeliveryFormPage> {
  final _vehicleLoadInfoIdController = TextEditingController();
  final _driverIdController = TextEditingController();
  final _deliveryDateController = TextEditingController();
  final _couponSeriesController = TextEditingController();
  final _transactionIdController = TextEditingController();
  final _couponFromController = TextEditingController();
  final _couponToController = TextEditingController();
  final _cashAmountController = TextEditingController(text: '0');
  final _bankAmountController = TextEditingController(text: '0');
  final _posAmountController = TextEditingController(text: '0');
  final _couponAmountController = TextEditingController(text: '0');
  final _creditAmountController = TextEditingController(text: '0');
  final _couponQuantityController = TextEditingController(text: '0');
  final _bankTransactionIdController = TextEditingController();
  final _posTransactionIdController = TextEditingController();

  Map<String, Map<String, dynamic>> _bottleQuantities = {};
  Map<String, Map<String, dynamic>> _emptyReturns = {};

  String? _selectedCustomerId;
  dynamic riyalPng;
  bool _receivedByDriver = false;
  final String _salesManagerId = const Uuid().v4();
  double _actualCreditAmount = 0.0;

  bool isBottleQuantities = false;
  bool isReturnBottle = false;
  bool isLoading = false;
  TextEditingController searchController = TextEditingController();
  List<CustomerIds> filteredCustomers = [];
  List<CustomerIds> customerList = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _vehicleLoadInfoIdController.dispose();
    _driverIdController.dispose();
    _deliveryDateController.dispose();
    _couponSeriesController.dispose();
    _transactionIdController.dispose();
    _cashAmountController.dispose();
    _bankAmountController.dispose();
    _posAmountController.dispose();
    _couponAmountController.dispose();
    _creditAmountController.dispose();
    _couponQuantityController.dispose();
    _bankTransactionIdController.dispose();
    _posTransactionIdController.dispose();
    _couponFromController.dispose();
    _couponToController.dispose();
    _bottleQuantities.forEach((key, bottle) {
      bottle['quantity'].dispose();
    });
    _emptyReturns.forEach((key, returnItem) {
      returnItem['quantity'].dispose();
    });
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final arabicFontData = await rootBundle.load(
        'assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
    riyalPng = await rootBundle.load('assets/images/rs.png');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final state = context.read<HomeScreenCubit>().state;
    _vehicleLoadInfoIdController.text =
        prefs.getString('current_load_id') ?? '';

    print("_vehicleLoadInfoIdController.text.toString");
    print(_vehicleLoadInfoIdController.text.toString());

    // if (state.status == HomeScreenStatus.homeStatusSuccess &&
    //     state.responseData != null) {
    _driverIdController.text =
        widget.homeScreenResponse?.driver?.driverId ?? '';

    final bottles = widget.homeScreenResponse?.bottleQuantities ?? [];
    print("All bottle data");
    print(jsonEncode(bottles));
    _bottleQuantities = {
      for (var bottle in bottles)
        bottle.bottleId ?? '': {
          'bottleId': bottle.bottleId,
          'bottleName': bottle.bottleName,
          'mrp': double.tryParse(bottle.bottleMrp ?? '0.0') ?? 0.0,
          'rate': double.tryParse(bottle.bottleRate ?? '0.0') ?? 0.0,
          'quantity': TextEditingController(text: '0'),
          'bottleUnit': bottle.quantity
        }
    };

    bool hasBottles = false;
    for (var bottleItem in bottles) {
      final bottle = _bottleQuantities[bottleItem.bottleId ?? ''] ?? {};
      final deliveredBottle = state
          .responseData?.responseData?.vehicleInventorySummary?.bottles
          ?.firstWhere(
        (b) => b.bottleName == bottleItem.bottleName,
        orElse: () => BottleSummary(
          bottleName: bottleItem.bottleName,
          units: 0,
          value: bottleItem.quantity,
        ),
      );
      final remainingUnits =
          (bottleItem.quantity ?? 0) - (deliveredBottle?.units ?? 0);
      if (remainingUnits > 0 &&
          (int.tryParse(bottle['quantity']?.text ?? '0') ?? 0) >= 0) {
        hasBottles = true;
        break;
      }
    }

    setState(() {
      isBottleQuantities = hasBottles;
    });

    developer.log('Initialized bottle quantities: $_bottleQuantities',
        name: 'DeliveryFormPage');
    _updateCreditAmount();
    // }

    _deliveryDateController.text =
        DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  void _updateEmptyReturns() {
    final customers = widget.homeScreenResponse?.customerIds ?? [];
    _emptyReturns.forEach((key, returnItem) {
      returnItem['quantity'].dispose();
    });
    _emptyReturns.clear();

    final selectedCustomer = customers.firstWhere(
      (customer) => customer.customerId == _selectedCustomerId,
      orElse: () =>
          CustomerIds(customerId: null, customerName: null, returns: []),
    );

    if (selectedCustomer.returns != null &&
        selectedCustomer.returns!.isNotEmpty) {
      _emptyReturns = {
        for (var returnItem in (selectedCustomer.returns ?? []))
          returnItem['bottle_id'] ?? '': {
            'bottleId': returnItem['bottle_id'],
            'bottleName': returnItem['bottle_name'],
            'quantity': TextEditingController(text: '0'),
          }
      };
      setState(() {
        isReturnBottle = true;
      });
    } else {
      setState(() {
        isReturnBottle = false;
      });
    }

    // Re-check bottle availability with sorting
    final bottles = (widget.homeScreenResponse?.bottleQuantities ?? [])
      ..sort((a, b) {
        final num orderA = a.sort_order ?? 0;
        final num orderB = b.sort_order ?? 0;
        return orderA.compareTo(orderB);
      });

    bool hasBottles = false;
    for (var bottleItem in bottles) {
      final bottle = _bottleQuantities[bottleItem.bottleId ?? ''] ?? {};
      final deliveredBottle = widget
          .homeScreenResponse?.vehicleInventorySummary?.bottles
          ?.firstWhere(
        (b) => b.bottleName == bottleItem.bottleName,
        orElse: () => BottleSummary(
          bottleName: bottleItem.bottleName,
          units: 0,
          value: bottleItem.quantity,
        ),
      );
      final remainingUnits =
          (bottleItem.quantity ?? 0) - (deliveredBottle?.units ?? 0);
      if (remainingUnits > 0 &&
          (int.tryParse(bottle['quantity']?.text ?? '0') ?? 0) >= 0) {
        hasBottles = true;
        break;
      }
    }

    setState(() {
      isBottleQuantities = hasBottles;
    });

    developer.log(
        'Updated empty returns for customer $_selectedCustomerId: $_emptyReturns',
        name: 'DeliveryFormPage');
    _updateCreditAmount();
  }

  Future<void> _pickDate() async {
    if (_selectedCustomerId == null) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _deliveryDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  double _calculateTotalAmount() {
    double total = 0.0;
    _bottleQuantities.forEach((key, bottle) {
      final quantity = int.tryParse(bottle['quantity'].text) ?? 0;
      final rate = bottle['rate'] as double? ?? 0.0;
      total += quantity * rate;
    });
    return total;
  }

  double _calculateTotalPaymentAmount({bool excludeCredit = false}) {
    double total = 0.0;
    if (!excludeCredit) {
      total += (double.tryParse(_creditAmountController.text) ?? 0.0);
    }
    total += (double.tryParse(_cashAmountController.text) ?? 0.0) +
        (double.tryParse(_bankAmountController.text) ?? 0.0) +
        (double.tryParse(_posAmountController.text) ?? 0.0) +
        (double.tryParse(_couponAmountController.text) ?? 0.0);
    return total;
  }

  void _updateCreditAmount() {
    final totalAmount = _calculateTotalAmount();
    final otherPayments = _calculateTotalPaymentAmount(excludeCredit: true);
    final creditAmount = totalAmount - otherPayments;
    _actualCreditAmount = creditAmount;
    _creditAmountController.text =
        creditAmount >= 0 ? creditAmount.toStringAsFixed(2) : '0.00';
  }

  void _clearZeroOnFocus(TextEditingController controller) {
    if (controller.text == '0' || controller.text == '0.00') {
      controller.clear();
    }
  }

  Future<void> _submitForm() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_selectedCustomerId == null) return;

    final couponQuantity = int.tryParse(_couponQuantityController.text) ?? 0;
    if (couponQuantity > 0) {
      if (_couponFromController.text.isEmpty ||
          _couponToController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please enter Coupon From and Coupon To')),
        );
        return;
      }
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Submission'),
          content: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontFamily: 'Poppins',
              ),
              children: [
                TextSpan(
                  text: _actualCreditAmount > 0
                      ? 'Are you sure you want to submit this delivery with a credit amount of '
                      : 'Are you sure you want to submit this delivery?',
                ),
                if (_actualCreditAmount > 0) ...[
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Image.asset(
                      "assets/images/rs.png",
                      height: 12,
                      width: 15,
                    ),
                  ),
                  TextSpan(
                    text: '${_actualCreditAmount.toStringAsFixed(2)}?',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  isLoading = true;
                });
                Navigator.of(context).pop(true);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final financialOverview = <Map<String, dynamic>>[];

    if ((double.tryParse(_cashAmountController.text) ?? 0.0) > 0) {
      financialOverview.add({
        "payment_mode": "cash",
        "amount": double.parse(_cashAmountController.text.isEmpty
            ? '0'
            : _cashAmountController.text),
        "received_by_driver": true,
        "coupon_series": null,
        "transaction_id": null,
        "remarks": "Payed by cash"
      });
    }
    if ((double.tryParse(_bankAmountController.text) ?? 0.0) > 0) {
      financialOverview.add({
        "payment_mode": "bank",
        "amount": double.parse(_bankAmountController.text.isEmpty
            ? '0'
            : _bankAmountController.text),
        "received_by_driver": true,
        "coupon_series": null,
        "transaction_id": _bankTransactionIdController.text,
        "remarks": "Payed by bank transaction"
      });
    }
    if ((double.tryParse(_posAmountController.text) ?? 0.0) > 0) {
      financialOverview.add({
        "payment_mode": "pos",
        "amount": double.parse(_posAmountController.text.isEmpty
            ? '0'
            : _posAmountController.text),
        "received_by_driver": true,
        "coupon_series": null,
        "transaction_id": _posTransactionIdController.text,
        "remarks": "Payed by pos transaction"
      });
    }
    if ((double.tryParse(_couponAmountController.text) ?? 0.0) > 0) {
      final couponCode =
          '${_couponFromController.text}-${_couponToController.text}';
      financialOverview.add({
        "payment_mode": "coupon",
        "amount": double.parse(_couponAmountController.text.isEmpty
            ? '0'
            : _couponAmountController.text),
        "received_by_driver": true,
        "coupon_series": _couponSeriesController.text,
        "coupon_id": "",
        "transaction_id": null,
        "coupon_quantity": int.parse(_couponQuantityController.text.isEmpty
            ? '0'
            : _couponQuantityController.text),
        "coupon_from": _couponFromController.text,
        "coupon_to": _couponToController.text,
        "coupon_code": couponCode,
        "remarks": "Payed by coupon"
      });
    }
    if (_actualCreditAmount != 0) {
      financialOverview.add({
        "payment_mode": "credit",
        "amount": _actualCreditAmount,
        "received_by_driver": false,
        "coupon_series": null,
        "transaction_id": null,
        "remarks": _actualCreditAmount > 0 ? "Credit dues" : "Credit refund"
      });
    }
    print("Bootle details");
    // print(jsonEncode(_bottleQuantities.values));
    print(_bottleQuantities.values.toString());

    final body = {
      // "vehicle_load_info_id": _vehicleLoadInxfoIdController.text,
      "vehicle_load_info_id": widget.loadId,
      "driver_id": _driverIdController.text,
      "customer_id": _selectedCustomerId ?? '',
      "sales_manager_id": _salesManagerId,
      "delivery_date": _deliveryDateController.text,
      "status": "delivered",
      "bottle_quantities": _bottleQuantities.values
          .where((bottle) => (int.tryParse(bottle['quantity'].text) ?? 0) > 0)
          .map((bottle) => {
                "bottle_id": bottle['bottleId'],
                "quantity": int.parse(bottle['quantity'].text.isEmpty
                    ? '0'
                    : bottle['quantity'].text),
                "price": bottle['rate'],
              })
          .toList(),
      "financial_overview": financialOverview,
      "total_empty_returns": _emptyReturns.values
          .where((returnItem) =>
              (int.tryParse(returnItem['quantity'].text) ?? 0) > 0)
          .map((returnItem) => {
                "bottle_id": returnItem['bottleId'],
                "bottle_name": returnItem['bottleName'],
                "quantity": int.parse(returnItem['quantity'].text.isEmpty
                    ? '0'
                    : returnItem['quantity'].text),
              })
          .toList(),
    };

    try {
      developer.log('Submitting form with body: $body',
          name: 'DeliveryFormPage');
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/delivery'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );
      developer.log("response: ${response.body}", name: 'DeliveryFormPage');
      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delivery submitted successfully')),
        );
        Navigator.pop(context, true);
        setState(() {
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });

        final responseBody = jsonDecode(response.body);

        String errorMessage = "Something went wrong";

        if (responseBody is Map && responseBody.containsKey("message")) {
          errorMessage = responseBody["message"];
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } catch (e) {
      developer.log(e.toString(), name: 'DeliveryFormPage');
      setState(() {
        isLoading = false;
      });
      print("error message in e");
      print(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _filterCustomers() {
    final query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredCustomers = customerList;
      } else {
        filteredCustomers = customerList
            .where((customer) =>
                (customer.customerName ?? '').toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFormEnabled = _selectedCustomerId != null;
    final isAmountFieldsEnabled = isFormEnabled && isBottleQuantities;

    if (!isBottleQuantities) {
      _cashAmountController.text = '0';
      _bankAmountController.text = '0';
      _posAmountController.text = '0';
      _couponAmountController.text = '0';
      _creditAmountController.text = '0';
      _couponQuantityController.text = '0';
      _bankTransactionIdController.clear();
      _posTransactionIdController.clear();
      _couponFromController.clear();
      _couponToController.clear();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF083663),
        title: const Text(
          'Delivery Form',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlocBuilder<HomeScreenCubit, HomeScreenState>(
              builder: (context, state) {
                List<CustomerIds> customers = [];

                // if (state.status == HomeScreenStatus.homeStatusSuccess &&
                //     state.responseData != null &&
                //     widget.homeScreenResponse is HomeScreenResponse) {

                customers = widget.homeScreenResponse?.customerIds ?? [];

                // If it's NearestCustomerListResponse or any other type → customers remain empty

                if (customerList.isEmpty && customers.isNotEmpty) {
                  customerList = List.from(customers);
                  filteredCustomers = List.from(customers);
                }

                if (customers.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        "No customers available for delivery at this time",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final selectedCustomer = _selectedCustomerId != null
                    ? customers.firstWhere(
                        (c) => c.customerId == _selectedCustomerId,
                        orElse: () => CustomerIds(
                          customerId: null,
                          customerName: null,
                          returns: [],
                          coupons: [],
                          pendingAmount: 0,
                        ),
                      )
                    : null;

                final totalCouponQuantity =
                    selectedCustomer?.coupons?.fold<double>(
                          0.0,
                          (sum, coupon) {
                            final quantityStr =
                                coupon['coupon_quantity']?.toString() ?? '0';
                            return sum + (double.tryParse(quantityStr) ?? 0.0);
                          },
                        ) ??
                        0.0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (customerList.isNotEmpty)
                      DropdownSearch<CustomerIds>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            decoration: const InputDecoration(
                              labelText: 'Search Customer',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                          emptyBuilder: (context, searchEntry) => const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              'No customers found',
                              style: TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          itemBuilder: (context, item, isSelected) => ListTile(
                            title: Text(item.customerName.toString()),
                            subtitle:
                                Text('Code: ${item.customer_code.toString()}'),
                            selected: isSelected,
                          ),
                        ),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Select Customer *',
                            border: const OutlineInputBorder(),
                            suffixIcon: _selectedCustomerId != null
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      setState(() {
                                        _selectedCustomerId = null;
                                        _updateEmptyReturns();
                                      });
                                    },
                                  )
                                : null,
                          ),
                        ),
                        items: customerList,
                        itemAsString: (item) => item.customer_code.toString(),
                        filterFn: (customer, filter) {
                          final name =
                              customer.customerName.toString().toLowerCase();
                          final code =
                              customer.customer_code.toString().toLowerCase();
                          final query = filter.toLowerCase();
                          return name.contains(query) || code.contains(query);
                        },
                        selectedItem: _selectedCustomerId != null
                            ? customerList.firstWhere(
                                (c) => c.customerId == _selectedCustomerId,
                                orElse: () => customerList.first,
                              )
                            : null,
                        onChanged: (item) {
                          if (item != null) {
                            setState(() {
                              _selectedCustomerId = item.customerId;
                              print(
                                  "Selected Customer ID: $_selectedCustomerId");
                              _updateEmptyReturns();
                            });
                          }
                        },
                      )
                    else
                      const Text(
                        'No customers available',
                        style: TextStyle(color: Colors.red),
                      ),
                    const SizedBox(height: 16),
                    if (_selectedCustomerId != null &&
                        selectedCustomer != null) ...[
                      const Text(
                        'Customer Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Returns:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                if (selectedCustomer.returns != null &&
                                    selectedCustomer.returns!.isNotEmpty)
                                  ...selectedCustomer.returns!
                                      .map<Widget>((returnItem) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4.0),
                                      child: Text(
                                        '${returnItem['bottle_name'] ?? 'Unknown'}: ${returnItem['quantity'] ?? 0}',
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Poppins'),
                                      ),
                                    );
                                  }).toList()
                                else
                                  const Text(
                                    'No returns',
                                    style: TextStyle(
                                        fontSize: 14, fontFamily: 'Poppins'),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      'Credit:',
                                      style: TextStyle(
                                          fontSize: 14, fontFamily: 'Poppins'),
                                    ),
                                    Image.asset("assets/images/rs.png",
                                        height: 12, width: 15),
                                    Text(
                                      '${selectedCustomer.pendingAmount?.toStringAsFixed(2) ?? '0.00'}',
                                      style: const TextStyle(
                                          fontSize: 14, fontFamily: 'Poppins'),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Coupons: $totalCouponQuantity',
                                      style: const TextStyle(
                                          fontSize: 14, fontFamily: 'Poppins'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Visibility(
              visible: isFormEnabled,
              child: Column(
                children: [
                  TextField(
                    controller: _deliveryDateController,
                    decoration: InputDecoration(
                      labelText: 'Delivery Date',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: _pickDate,
                      ),
                    ),
                    readOnly: true,
                    enabled: isFormEnabled,
                  ),
                  const SizedBox(height: 16),
                  if (isBottleQuantities) ...[
                    const Text('Bottle Quantities',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    BlocBuilder<HomeScreenCubit, HomeScreenState>(
                      builder: (context, state) {
                        // Use the home screen data passed into this page
                        var bottles =
                            (widget.homeScreenResponse?.bottleQuantities ?? [])
                              ..sort((a, b) {
                                final num orderA = a.sort_order ?? 0;
                                final num orderB = b.sort_order ?? 0;
                                return orderA.compareTo(orderB);
                              });

                        return Column(
                          children: bottles.where((bottleItem) {
                            final bottle =
                                _bottleQuantities[bottleItem.bottleId ?? ''] ??
                                    {};
                            final deliveredBottle = widget.homeScreenResponse
                                ?.vehicleInventorySummary?.bottles
                                ?.firstWhere(
                              (b) => b.bottleName == bottleItem.bottleName,
                              orElse: () => BottleSummary(
                                bottleName: bottleItem.bottleName,
                                units: 0,
                                value: bottleItem.quantity,
                              ),
                            );
                            final remainingUnits = (bottleItem.quantity ?? 0) -
                                (deliveredBottle?.units ?? 0);
                            return remainingUnits > 0 &&
                                (int.tryParse(
                                            bottle['quantity']?.text ?? '0') ??
                                        0) >=
                                    0;
                          }).map<Widget>((bottleItem) {
                            final bottle =
                                _bottleQuantities[bottleItem.bottleId ?? ''] ??
                                    {};
                            final quantity =
                                int.tryParse(bottle['quantity']?.text ?? '0') ??
                                    0;
                            final rate = bottle['rate'] as double? ?? 0.0;

                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          bottle['bottleName'] ?? 'Unknown',
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontFamily: 'Poppins'),
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            const Text('Rate:',
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    fontFamily: 'Poppins')),
                                            Image.asset("assets/images/rs.png",
                                                height: 12, width: 15),
                                            Text('${rate.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                    fontSize: 14,
                                                    fontFamily: 'Poppins')),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: bottle['quantity'],
                                          decoration: const InputDecoration(
                                              labelText: 'Quantity'),
                                          keyboardType: TextInputType.number,
                                          enabled: isFormEnabled,
                                          onChanged: (value) => setState(
                                              () => _updateCreditAmount()),
                                          onTap: () => _clearZeroOnFocus(
                                              bottle['quantity']),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (quantity > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Row(
                                        children: [
                                          const Text('Amount: ',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontFamily: 'Poppins')),
                                          Image.asset("assets/images/rs.png",
                                              height: 12, width: 15),
                                          Text(
                                              '${(quantity * rate).toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                  fontSize: 14,
                                                  fontFamily: 'Poppins')),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Total Amount: ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              color: Color(0xFF083663),
                            ),
                          ),
                          Image.asset("assets/images/rs.png",
                              height: 12, width: 15),
                          Text(
                            '${_calculateTotalAmount().toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              color: Color(0xFF083663),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (isReturnBottle)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Empty Returns',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        ..._emptyReturns.entries.map<Widget>((entry) {
                          final returnItem = entry.value;
                          final quantity = int.tryParse(
                                  returnItem['quantity']?.text ?? '0') ??
                              0;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  returnItem['bottleName'] ?? 'Unknown',
                                  style: const TextStyle(
                                      fontSize: 14, fontFamily: 'Poppins'),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: returnItem['quantity'],
                                        decoration: const InputDecoration(
                                            labelText: 'Quantity'),
                                        keyboardType: TextInputType.number,
                                        enabled: isFormEnabled,
                                        onChanged: (value) => setState(() {}),
                                        onTap: () => _clearZeroOnFocus(
                                            returnItem['quantity']),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  const SizedBox(height: 16),
                  const Text('Payment Details',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: TextField(
                      controller: _cashAmountController,
                      decoration:
                          const InputDecoration(labelText: 'Cash Amount'),
                      keyboardType: TextInputType.number,
                      enabled: isAmountFieldsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _updateCreditAmount();
                        });
                      },
                      onTap: () => _clearZeroOnFocus(_cashAmountController),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _bankAmountController,
                          decoration:
                              const InputDecoration(labelText: 'Bank Amount'),
                          keyboardType: TextInputType.number,
                          enabled: isAmountFieldsEnabled,
                          onChanged: (value) {
                            setState(() {
                              _updateCreditAmount();
                            });
                          },
                          onTap: () => _clearZeroOnFocus(_bankAmountController),
                        ),
                        if ((double.tryParse(_bankAmountController.text) ??
                                0.0) >
                            0) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: _bankTransactionIdController,
                            decoration: const InputDecoration(
                                labelText: 'Bank Transaction ID'),
                            enabled: isAmountFieldsEnabled,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _posAmountController,
                          decoration:
                              const InputDecoration(labelText: 'POS Amount'),
                          keyboardType: TextInputType.number,
                          enabled: isAmountFieldsEnabled,
                          onChanged: (value) {
                            setState(() {
                              _updateCreditAmount();
                            });
                          },
                          onTap: () => _clearZeroOnFocus(_posAmountController),
                        ),
                        if ((double.tryParse(_posAmountController.text) ??
                                0.0) >
                            0) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: _posTransactionIdController,
                            decoration: const InputDecoration(
                                labelText: 'POS Transaction ID'),
                            enabled: isAmountFieldsEnabled,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _couponQuantityController,
                          decoration: const InputDecoration(
                              labelText: 'Coupon Quantity'),
                          keyboardType: TextInputType.number,
                          enabled: isAmountFieldsEnabled,
                          onChanged: (value) {
                            final state = context.read<HomeScreenCubit>().state;
                            final customers =
                                state.responseData?.responseData.customerIds ??
                                    [];
                            final selectedCustomer = customers.firstWhere(
                              (customer) =>
                                  customer.customerId == _selectedCustomerId,
                              orElse: () => CustomerIds(
                                customerId: null,
                                customerName: null,
                                returns: [],
                                coupons: [],
                                pendingAmount: 0,
                              ),
                            );
                            final quantity = int.tryParse(value) ?? 0;
                            final couponPrice =
                                selectedCustomer.coupons?.isNotEmpty == true
                                    ? (double.tryParse(selectedCustomer
                                            .coupons!.first['coupon_price']!
                                            .toString()) ??
                                        25.0)
                                    : 25.0;
                            final couponAmount = quantity * couponPrice;
                            _couponAmountController.text =
                                couponAmount.toStringAsFixed(2);
                            setState(() {
                              _updateCreditAmount();
                            });
                          },
                          onTap: () =>
                              _clearZeroOnFocus(_couponQuantityController),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _couponAmountController,
                          decoration:
                              const InputDecoration(labelText: 'Coupon Amount'),
                          keyboardType: TextInputType.number,
                          enabled: isAmountFieldsEnabled,
                          onChanged: (value) {
                            setState(() {
                              _updateCreditAmount();
                            });
                          },
                          onTap: () =>
                              _clearZeroOnFocus(_couponAmountController),
                        ),
                        const SizedBox(height: 8),
                        if ((int.tryParse(_couponQuantityController.text) ??
                                0) >
                            0) ...[
                          TextField(
                            controller: _couponFromController,
                            decoration:
                                const InputDecoration(labelText: 'Coupon From'),
                            enabled: isAmountFieldsEnabled,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _couponToController,
                            decoration:
                                const InputDecoration(labelText: 'Coupon To'),
                            enabled: isAmountFieldsEnabled,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: TextField(
                      controller: _creditAmountController,
                      decoration:
                          const InputDecoration(labelText: 'Credit Amount'),
                      keyboardType: TextInputType.number,
                      enabled: isAmountFieldsEnabled,
                      onChanged: (value) => setState(() {}),
                      onTap: () => _clearZeroOnFocus(_creditAmountController),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Total Payment Amount: ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            color: Color(0xFF083663),
                          ),
                        ),
                        Image.asset("assets/images/rs.png",
                            height: 12, width: 15),
                        Text(
                          '${_calculateTotalPaymentAmount().toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            color: Color(0xFF083663),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      isLoading == true
                          ? CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: isFormEnabled ? _submitForm : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFDC664A),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text(
                                'Submit',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
