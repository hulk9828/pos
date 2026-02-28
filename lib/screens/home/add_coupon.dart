import 'package:delivery_person_app/logic/cubits/home_screen_cubit.dart';
import 'package:delivery_person_app/logic/states/home_screen_state.dart';
import 'package:delivery_person_app/logic/models/home_screen_response.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:delivery_person_app/utils/constants.dart';
import 'dart:developer' as developer;
import 'package:flutter/services.dart';

class AddCouponPage extends StatefulWidget {
  const AddCouponPage({super.key});

  @override
  _AddCouponPageState createState() => _AddCouponPageState();
}

class _AddCouponPageState extends State<AddCouponPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCustomerId;
  final _couponNameController = TextEditingController();
  final _couponFromController = TextEditingController();
  final _couponToController = TextEditingController();
  final _couponQuantityController = TextEditingController();
  final _couponPriceController = TextEditingController();
  final Map<String, TextEditingController> _paymentAmountControllers = {
    'cash': TextEditingController(),
    'bank': TextEditingController(),
    'pos': TextEditingController(),
  };
  final Map<String, TextEditingController> _transactionIdControllers = {
    'bank': TextEditingController(),
    'pos': TextEditingController(),
  };
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  bool _isCouponToEnabled = true;
  TextEditingController searchController = TextEditingController();

  List<CustomerIds> filteredCustomers = [];
  List<CustomerIds> customerList = [];

  @override
  void initState() {
    super.initState();
    _loadHomeScreenData();
    _couponQuantityController.addListener(_updateCouponToField);
    _couponFromController.addListener(_syncCouponToWhenQuantityIsOne);
    _couponQuantityController.addListener(_updateTotalAmount);
    _couponPriceController.addListener(_updateTotalAmount);
    _paymentAmountControllers.forEach((key, controller) {
      controller.addListener(_updateTotalAmount);
    });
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
  void _updateCouponToField() {
    final quantity = int.tryParse(_couponQuantityController.text) ?? 0;
    setState(() {
      _isCouponToEnabled = quantity != 1;
      if (quantity == 1) {
        _couponToController.text = _couponFromController.text;
      }
    });
  }

  void _syncCouponToWhenQuantityIsOne() {
    final quantity = int.tryParse(_couponQuantityController.text) ?? 0;
    if (quantity == 1) {
      setState(() {
        _couponToController.text = _couponFromController.text;
      });
    }
  }

  void _updateTotalAmount() {
    setState(() {});
  }

  double get _couponTotalAmount {
    final quantity = int.tryParse(_couponQuantityController.text) ?? 0;
    final price = double.tryParse(_couponPriceController.text) ?? 0.0;
    return quantity * price;
  }

  double get _totalPaymentAmount {
    return _paymentAmountControllers.values.fold(0.0, (sum, controller) {
      return sum + (double.tryParse(controller.text) ?? 0.0);
    });
  }

  bool get _isPaymentValid {
    return (_totalPaymentAmount - _couponTotalAmount).abs() < 0.01;
  }

  Future<void> _loadHomeScreenData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final loadingInfoId = prefs.getString('current_load_id') ?? '';
    context.read<HomeScreenCubit>().getHomeScreen(token, loadingInfoId);
    developer.log('Fetching home screen data for AddCouponPage', name: 'AddCouponPage');
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _isPaymentValid) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _successMessage = null;
      });

      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token') ?? '';
        final userId = prefs.getString('user_id') ?? '';

        // Step 1: Create the coupon
        final couponUrl = Uri.parse('${ApiConstants.baseUrl}/api/v1/coupons');
        final couponBody = jsonEncode({
          'customer_id': _selectedCustomerId,
          'coupon_name': _couponNameController.text,
          'coupon_from': _couponFromController.text,
          'coupon_to': _couponToController.text,
          'coupon_quantity': int.tryParse(_couponQuantityController.text) ?? 0,
          'coupon_price': double.tryParse(_couponPriceController.text) ?? 0.0,
          'coupon_total_amount': _couponTotalAmount,
        });

        final couponResponse = await http.post(
          couponUrl,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: couponBody,
        );

        if (couponResponse.statusCode == 200 || couponResponse.statusCode == 201) {
          final couponData = jsonDecode(couponResponse.body);
          final couponId = couponData['coupon_id'];

          // Step 2: Create payment records for each payment mode with non-zero amount
          final paymentUrl = Uri.parse('${ApiConstants.baseUrl}/api/v1/coupons/create-payment');
          for (var entry in _paymentAmountControllers.entries) {
            final paymentMode = entry.key;
            final amount = double.tryParse(entry.value.text) ?? 0.0;
            if (amount > 0) {
              final transactionId = (paymentMode == 'bank' || paymentMode == 'pos')
                  ? _transactionIdControllers[paymentMode]?.text.isEmpty ?? true
                      ? null
                      : _transactionIdControllers[paymentMode]!.text
                  : null;

              final paymentBody = jsonEncode({
                'coupon_id': couponId,
                'payment_mode': paymentMode,
                'amount': amount,
                'transaction_id': transactionId,
                'created_by': userId,
              });

              final paymentResponse = await http.post(
                paymentUrl,
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                body: paymentBody,
              );

              if (paymentResponse.statusCode != 200 && paymentResponse.statusCode != 201) {
                setState(() {
                  _errorMessage = 'Failed to add payment for $paymentMode: ${paymentResponse.reasonPhrase}';
                });
                developer.log('Failed to add payment for $paymentMode: ${paymentResponse.statusCode} - ${paymentResponse.body}', name: 'AddCouponPage');
                return;
              }
            }
          }

          setState(() {
            _successMessage = 'Coupon and payments added successfully!';
            _formKey.currentState!.reset();
            _selectedCustomerId = null;
            _couponNameController.clear();
            _couponFromController.clear();
            _couponToController.clear();
            _couponQuantityController.clear();
            _couponPriceController.clear();
            _paymentAmountControllers.forEach((key, controller) => controller.clear());
            _transactionIdControllers.forEach((key, controller) => controller.clear());
            _isCouponToEnabled = true;
            searchController.clear();
          });
          developer.log('Coupon and payments added successfully: ${couponResponse.body}', name: 'AddCouponPage');
          Navigator.pop(context, true);
        } else {
          setState(() {
            _errorMessage = 'Failed to add coupon: ${couponResponse.reasonPhrase}';
          });
          developer.log('Failed to add coupon: ${couponResponse.statusCode} - ${couponResponse.body}', name: 'AddCouponPage');
        }
      } catch (e) {
        setState(() {
          _errorMessage = 'Error: $e';
        });
        developer.log('Error submitting coupon/payments: $e', name: 'AddCouponPage');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else if (!_isPaymentValid) {
      setState(() {
        _errorMessage = 'Total payment amount ($_totalPaymentAmount) must equal coupon total amount ($_couponTotalAmount)';
      });
    }
  }

  @override
  void dispose() {
    _couponFromController.removeListener(_syncCouponToWhenQuantityIsOne);
    _couponQuantityController.removeListener(_updateCouponToField);
    _couponQuantityController.removeListener(_updateTotalAmount);
    _couponPriceController.removeListener(_updateTotalAmount);
    _paymentAmountControllers.forEach((key, controller) {
      controller.removeListener(_updateTotalAmount);
      controller.dispose();
    });
    _transactionIdControllers.forEach((key, controller) {
      controller.dispose();
    });
    _couponNameController.dispose();
    _couponFromController.dispose();
    _couponToController.dispose();
    _couponQuantityController.dispose();
    _couponPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFormEnabled = _selectedCustomerId != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF083663),
        title: const Text(
          'Add Coupon',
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
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<HomeScreenCubit, HomeScreenState>(
                builder: (context, state) {
                  List<CustomerIds> customers = [];

                  // Safely access customerIds only if it's HomeScreenResponse
                  if (state.status == HomeScreenStatus.homeStatusSuccess &&
                      state.responseData != null &&
                      state.responseData!.responseData is HomeScreenResponse) {
                    final homeResponse =
                    state.responseData!.responseData as HomeScreenResponse;
                    customers = homeResponse.customerIds ?? [];
                  }
                  // If it's NearestCustomerListResponse or any other type → customers remain empty

                  if (customerList.isEmpty && customers.isNotEmpty) {
                    customerList = List.from(customers);
                    filteredCustomers = List.from(customers);
                  }

                  if (customers.isEmpty &&
                      state.status == HomeScreenStatus.homeStatusSuccess) {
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
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                            emptyBuilder: (context, searchEntry) => const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                'No customers found',
                                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
                              ),
                            ),
                            itemBuilder: (context, item, isSelected) => ListTile(
                              title: Text(item.customerName.toString()),
                              subtitle: Text('Code: ${item.customer_code ?? 'N/A'}'),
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
                                    // _updateEmptyReturns();
                                  });
                                },
                              )
                                  : null,
                            ),
                          ),
                          items: customerList, // ✅ List<CustomerIds>
                          itemAsString: (item) => item.customer_code.toString(),

                          // ✅ Filter by both name and code
                          filterFn: (customer, filter) {
                            final name = customer.customerName?.toLowerCase() ?? '';
                            final code = customer.customer_code?.toLowerCase() ?? '';
                            final query = filter.toLowerCase();
                            return name.contains(query) || code.contains(query);
                          },

                          selectedItem: _selectedCustomerId != null
                              ? customerList.firstWhere(
                                (c) => c.customerId.toString() == _selectedCustomerId,
                            orElse: () => customerList.first,
                          )
                              : null,

                          onChanged: (item) {
                            if (item != null) {
                              setState(() {
                                _selectedCustomerId = item.customerId.toString();
                                // _updateEmptyReturns();
                              });
                            }
                          },
                        )
                      else
                        const Text(
                          'No customers available',
                          style: TextStyle(color: Colors.red),
                        ),
                      // TextFormField(
                      //   controller: searchController,
                      //   cursorColor: const Color(0xFF083663),
                      //   onChanged: (value) => _filterCustomers(),
                      //   style: const TextStyle(
                      //     fontSize: 14,
                      //     fontFamily: "Poppins",
                      //     fontWeight: FontWeight.w400,
                      //     color: Colors.black,
                      //   ),
                      //   decoration: InputDecoration(
                      //     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      //     hintText: "Search customer",
                      //     hintStyle: const TextStyle(
                      //       fontSize: 14,
                      //       fontFamily: "Poppins",
                      //       fontWeight: FontWeight.w500,
                      //       color: Colors.black45,
                      //     ),
                      //     prefixIcon: const Icon(Icons.search, color: Color(0xFF083663)),
                      //     enabledBorder: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(12),
                      //       borderSide: const BorderSide(color: Color(0xFF083663)),
                      //     ),
                      //     focusedBorder: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(12),
                      //       borderSide: const BorderSide(color: Color(0xFF083663), width: 2),
                      //     ),
                      //     border: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(12),
                      //       borderSide: const BorderSide(color: Color(0xFF083663)),
                      //     ),
                      //   ),
                      // ),
                      //
                      // const SizedBox(height: 8),
                      //
                      // // Search Results List - Only show when search text is not empty
                      // if (searchController.text.isNotEmpty)
                      //   Container(
                      //     constraints: const BoxConstraints(maxHeight: 200),
                      //     child: filteredCustomers.isEmpty
                      //         ? const Padding(
                      //       padding: EdgeInsets.all(16.0),
                      //       child: Text(
                      //         "No customers found",
                      //         style: TextStyle(color: Colors.black54, fontSize: 14),
                      //         textAlign: TextAlign.center,
                      //       ),
                      //     )
                      //         : ListView.builder(
                      //       shrinkWrap: true,
                      //       physics: const ClampingScrollPhysics(),
                      //       itemCount: filteredCustomers.length,
                      //       itemBuilder: (context, index) {
                      //         final customer = filteredCustomers[index];
                      //         return InkWell(
                      //           onTap: () {
                      //             setState(() {
                      //               _selectedCustomerId = customer.customerId;
                      //               searchController.text = customer.customerName ?? '';
                      //               filteredCustomers = customerList;
                      //             });
                      //             FocusScope.of(context).unfocus();
                      //           },
                      //           child: Container(
                      //             padding: const EdgeInsets.symmetric(
                      //                 vertical: 12, horizontal: 16),
                      //             child: Text(
                      //               customer.customerName ?? 'Unknown',
                      //               style: const TextStyle(
                      //                 fontSize: 15,
                      //                 fontFamily: 'Poppins',
                      //                 color: Colors.black87,
                      //               ),
                      //             ),
                      //           ),
                      //         );
                      //       },
                      //     ),
                      //   ),
                      //
                      // const SizedBox(height: 16),
                      // DropdownButtonFormField<String>(
                      //   value: _selectedCustomerId,
                      //   decoration: const InputDecoration(
                      //     labelText: 'Customer',
                      //     border: OutlineInputBorder(),
                      //     labelStyle: TextStyle(
                      //       fontFamily: 'Poppins',
                      //       color: Color(0xFF083663),
                      //     ),
                      //   ),
                      //   items: customers
                      //       .map<DropdownMenuItem<String>>((customer) => DropdownMenuItem<String>(
                      //             value: customer.customerId,
                      //             child: Text(
                      //               customer.customerName ?? 'Unknown',
                      //               style: const TextStyle(
                      //                 fontFamily: 'Poppins',
                      //                 color: Colors.black,
                      //               ),
                      //             ),
                      //           ))
                      //       .toList(),
                      //   onChanged: (value) {
                      //     setState(() {
                      //       _selectedCustomerId = value;
                      //       searchController.clear();
                      //     });
                      //     developer.log('Selected customer ID: $value', name: 'AddCouponPage');
                      //   },
                      //   onTap: () {
                      //     searchController.clear(); // Clear search when dropdown tapped
                      //   },
                      //   validator: (value) {
                      //     if (value == null || value.isEmpty) {
                      //       return 'Please select a customer';
                      //     }
                      //     return null;
                      //   },
                      // ),
                      // const SizedBox(height: 16),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Visibility(
                visible: isFormEnabled,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _couponNameController,
                      decoration: const InputDecoration(
                        labelText: 'Coupon Book Series',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter coupon book series comma separated';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _couponQuantityController,
                      decoration: const InputDecoration(
                        labelText: 'Coupon Quantity',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a coupon quantity';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Please enter a valid quantity';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _couponFromController,
                      decoration: const InputDecoration(
                        labelText: 'Coupon From',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a coupon from value';
                        }
                        if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
                          return 'Please enter only alphanumeric characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _couponToController,
                      enabled: _isCouponToEnabled,
                      decoration: InputDecoration(
                        labelText: 'Coupon To',
                        border: const OutlineInputBorder(),
                        labelStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                        filled: !_isCouponToEnabled,
                        fillColor: Colors.grey[200],
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                      ],
                      validator: (value) {
                        if (!_isCouponToEnabled) return null;
                        if (value == null || value.isEmpty) {
                          return 'Please enter a coupon to value';
                        }
                        if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
                          return 'Please enter only alphanumeric characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _couponPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Coupon Price',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a coupon price';
                        }
                        if (double.tryParse(value) == null || double.parse(value) <= 0) {
                          return 'Please enter a valid price';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: 'Coupon Total Amount',
                        border: const OutlineInputBorder(),
                        labelStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      controller: TextEditingController(
                        text: _couponTotalAmount.toStringAsFixed(2),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Payment Details',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF083663),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._paymentAmountControllers.entries.map((entry) {
                      final paymentMode = entry.key;
                      final controller = entry.value;
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: TextFormField(
                              controller: controller,
                              decoration: InputDecoration(
                                labelText: '${paymentMode.toUpperCase()} Amount',
                                border: const OutlineInputBorder(),
                                labelStyle: const TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Color(0xFF083663),
                                ),
                              ),
                              style: const TextStyle(fontFamily: 'Poppins'),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  if (double.tryParse(value) == null || double.parse(value) < 0) {
                                    return 'Please enter a valid amount';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                          if (paymentMode == 'bank' || paymentMode == 'pos')
                            Visibility(
                              visible: (double.tryParse(controller.text) ?? 0.0) > 0,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: TextFormField(
                                  controller: _transactionIdControllers[paymentMode],
                                  decoration: InputDecoration(
                                    labelText: '${paymentMode.toUpperCase()} Transaction ID',
                                    border: const OutlineInputBorder(),
                                    labelStyle: const TextStyle(
                                      fontFamily: 'Poppins',
                                      color: Color(0xFF083663),
                                    ),
                                  ),
                                  style: const TextStyle(fontFamily: 'Poppins'),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                                  ],
                                  validator: (value) {
                                    if ((double.tryParse(controller.text) ?? 0.0) > 0 && (value == null || value.isEmpty)) {
                                      return 'Please enter a transaction ID for $paymentMode';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                    TextFormField(
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: 'Total Payment Amount',
                        border: const OutlineInputBorder(),
                        labelStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF083663),
                        ),
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                      style: const TextStyle(fontFamily: 'Poppins'),
                      controller: TextEditingController(
                        text: _totalPaymentAmount.toStringAsFixed(2),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_isLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Color(0xFF083663),
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: isFormEnabled ? _submitForm : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC664A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 4,
                            ),
                            child: const Text(
                              'Add Couxpon & Payments',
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
                    if (_successMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text(
                          _successMessage!,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.green,
                          ),
                        ),
                      ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}