// ignore_for_file: unused_field

import 'dart:developer';

import 'package:delivery_person_app/logic/cubits/home_screen_cubit.dart';
import 'package:delivery_person_app/logic/states/home_screen_state.dart';
import 'package:delivery_person_app/logic/models/home_screen_response.dart';
import 'package:delivery_person_app/screens/home/add_coupon.dart';
import 'package:delivery_person_app/screens/home/delivery_form_page.dart';
import 'package:delivery_person_app/screens/home/delivery_report.dart';
import 'package:delivery_person_app/screens/home/endtrip.dart';
import 'package:delivery_person_app/screens/home/notification.dart';
import 'package:delivery_person_app/screens/home/returns.dart';
import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import '../../logic/models/nearestcustomer.dart';
import '../../utils/preference_manager.dart';
import 'customerlist.dart';

final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final _odometerController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedStatus;
  String? _selectedCustomerId;
  String pageToken = "";
  String driverName = "";
  bool _isInitialLoad = true; // ← Prevents "No data" flash
  bool _isLocationFetching = false;
  HomeScreenResponse response = HomeScreenResponse();
  List<CustomerList> customerList = [];
  List<String> vehicleList = ["All"];
  String selectedVehicle = "";
  String token = "";
  String loadingInfoId = "";
  double latitude = 0.0;
  double longitude = 0.0;
  String vehicleLoadId = '';
  bool hasActiveTrip = false;
  bool hasPendingCustomers = false;
  num totalUnits = 0;
  num totalDelivered = 0;
  num totalRemaining = 0;
  num totalReturns = 0;
  num totalCash = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute? route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadHomeScreenData();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // MARK: - Pull to Refresh
  Future<void> _onRefresh() async {
    setState(() => _isInitialLoad = true);
    totalUnits = 0;
    totalDelivered = 0;
    totalRemaining = 0;
    totalReturns = 0;
    totalCash = 0;
    await _loadHomeScreenData();
  }

  Future<void> _loadHomeScreenData() async {
    token = await PreferenceManager.getStringValue(key: "token") ?? '';
    vehicleLoadId =
        await PreferenceManager.getStringValue(key: "current_load_id") ?? '';
    pageToken = token;

    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No valid token found')),
      );
      return;
    }
    context.read<HomeScreenCubit>().getHomeScreen(token, vehicleLoadId);
    await getCurrentLatLong();
  }

  // Future<void> _clearCurrentLoadId() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   if (prefs.containsKey('current_load_id')) {
  //     await prefs.remove('current_load_id');
  //     debugPrint('Previous current_load_id removed');
  //   }
  // }

  @override
  void didPopNext() {
    debugPrint('HomeScreen revealed, refreshing data');
    _onRefresh();
  }

  Future<void> saveLoadId(String loadId) async {
    debugPrint("Load ID saved: $loadId");
    loadingInfoId = loadId;
    await PreferenceManager.insertValue(
            key: "current_load_id", value: loadId) ??
        "";
    // await prefs.setString('current_load_id', loadId);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _showStatusDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Status'),
        children: ['Current', 'Upcoming', 'Delivered']
            .map((status) => SimpleDialogOption(
                  child: Text(status),
                  onPressed: () => Navigator.pop(context, status),
                ))
            .toList(),
      ),
    );
    if (result != null) {
      setState(() => _selectedStatus = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeScreenCubit, HomeScreenState>(
      builder: (context, state) {
        return Scaffold(
          floatingActionButton:
              (state.status != HomeScreenStatus.customerListLoading &&
                      state.status != HomeScreenStatus.homeStatusLoading)
                  ? _buildFAB()
                  : null,
          appBar: AppBar(
            backgroundColor: const Color(0xFF083663),
            title: BlocBuilder<HomeScreenCubit, HomeScreenState>(
              builder: (context, state) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Hey! $driverName',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    GestureDetector(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) {
                              return NotificationScreen();
                            },
                          ));
                        },
                        child: Icon(
                          Icons.notifications_none_outlined,
                          color: Colors.white,
                        ))
                    // const Text(
                    //   'Version : 1.0.0(14)',
                    //   style: TextStyle(
                    //     fontSize: 14,
                    //     fontFamily: 'Poppins',
                    //     color: Colors.white,
                    //   ),
                    // ),
                  ],
                );
              },
            ),
          ),
          body: RefreshIndicator(
            onRefresh: _onRefresh,
            color: const Color(0xFF083663),
            child: BlocConsumer<HomeScreenCubit, HomeScreenState>(
              listener: (context, state) {
                if (state.status == HomeScreenStatus.customerListSuccess) {
                  final nearestCustomerListResponse = state.responseData
                      ?.responseData as NearestCustomerListResponse;
                  customerList.clear();

                  if (nearestCustomerListResponse.data?.isNotEmpty == true) {
                    customerList.addAll(nearestCustomerListResponse.data!);
                  }

                  print("Customer list");
                  print(jsonEncode(customerList));
                }

                if (state.status == HomeScreenStatus.homeStatusError) {
                  response = HomeScreenResponse();
                  customerList.clear();
                  print('→ Home error → empty screen');
                  showToast(message: "No request found");
                }

                if (state.status == HomeScreenStatus.homeStatusSuccess) {
                  log("state.responseData?.responseData: ${state.responseData?.responseData}");
                  response = HomeScreenResponse();
                  log("state.responseData?.responseData: ${state.responseData?.responseData}");
                  response =
                      state.responseData?.responseData as HomeScreenResponse;

                  driverName = response.driver?.driverName.toString() ?? "";

                  hasActiveTrip = response.status?.toLowerCase() == 'pending' ||
                      response.vehicleLoadInfoId?.isNotEmpty == true;

                  hasPendingCustomers = customerList.any(
                    (c) => c.deliveryStatus?.toLowerCase() == 'pending',
                  );
                  setState(() {});
                }
              },
              builder: (context, state) {
                if (state.status == HomeScreenStatus.customerListLoading ||
                    state.status == HomeScreenStatus.homeStatusLoading) {
                  return Center(child: CircularProgressIndicator());
                }
                // ignore: prefer_is_empty
                return response.bottleQuantities?.length != 0
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 20, right: 20, top: 15, bottom: 100),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('VEHICLE INVENTORY',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Colors.black)),
                              const SizedBox(height: 4),
                              _buildVehicleInventoryCard(response),
                              const SizedBox(height: 4),
                              const Text('FINANCIAL OVERVIEW',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Colors.black)),
                              _buildFinancialOverviewCard(response),
                              const SizedBox(height: 8),
                              const Text('DELIVERY OVERVIEW',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Colors.black)),
                              const SizedBox(height: 8),
                              _buildScheduledDeliveriesCard(context, response),
                              const SizedBox(height: 8),
                              _buildNextStopCard(customerList),
                              const SizedBox(height: 8),
                              _buildDeliveryReportCard(context, response),
                              const SizedBox(height: 8),
                              _buildReturnsCard(context, response),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Not any trip in progress',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () async {
                                _loadHomeScreenData();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF083663),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text(
                                'Check Load Request',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                ;
              },
            ),
          ),
        );
      },
    );
  }

  // MARK: - UI Helpers
  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Select Option"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCenteredButton(
                  icon: Icons.person_add,
                  label: "Delivery",
                  onPressed: () async {
                    Navigator.pop(context);
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DeliveryFormPage(
                                loadId: vehicleLoadId,
                                homeScreenResponse: response,
                              )),
                    );
                    if (result == true) _onRefresh();
                  },
                ),
                const SizedBox(height: 10),
                _buildCenteredButton(
                  icon: Icons.delivery_dining,
                  label: "Coupons",
                  onPressed: () async {
                    Navigator.pop(context);
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddCouponPage()),
                    );
                    if (result == true) _onRefresh();
                  },
                ),
                const SizedBox(height: 10),
                _buildCenteredButton(
                  icon: Icons.card_giftcard,
                  label: "End Trip",
                  onPressed: () {
                    Navigator.pop(context);
                    //   _endTrip(response);

                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) {
                        return EndTripScreen(homeScreenResponse: response);
                      },
                    ));
                  },
                ),
                // const SizedBox(height: 10),
                // _buildCenteredButton(
                //   icon: Icons.delivery_dining,
                //   label: "New vehicle loading request",
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         // builder: (_) => DriverNoticePopup(token: token),
                //         builder: (_) => NotificationScreen(),
                //       ),
                //     );
                //   },
                // ),
              ],
            ),
          ),
        );
      },
      child: const Icon(Icons.add),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF083663),
      title: BlocBuilder<HomeScreenCubit, HomeScreenState>(
        builder: (_, state) => Text(
          'Hey! $driverName',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Not any trip in progress',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotificationScreen()),
                // MaterialPageRoute(builder: (_) => DriverNoticePopup(token: pageToken)),
              );
              if (result == true) _onRefresh();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF083663),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Check Load Request',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataScreen() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding:
            const EdgeInsets.only(left: 20, right: 20, top: 15, bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('VEHICLE INVENTORY',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: Colors.black)),
            const SizedBox(height: 4),
            _buildVehicleInventoryCard(response),
            const SizedBox(height: 4),
            const Text('FINANCIAL OVERVIEW',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: Colors.black)),
            _buildFinancialOverviewCard(response),
            const SizedBox(height: 8),
            const Text('DELIVERY OVERVIEW',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: Colors.black)),
            const SizedBox(height: 8),
            _buildScheduledDeliveriesCard(context, response),
            const SizedBox(height: 8),
            _buildNextStopCard(customerList),
            const SizedBox(height: 8),
            _buildDeliveryReportCard(context, response),
            const SizedBox(height: 8),
            _buildReturnsCard(context, response),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // MARK: - Cards (unchanged from your code)
  Widget _buildScheduledDeliveriesCard(
      BuildContext context, HomeScreenResponse response) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: MediaQuery.of(context).size.height * 0.1,
        width: double.infinity,
        decoration: BoxDecoration(
            color: const Color(0xFF083663).withAlpha(150),
            borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.only(top: 12, left: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Scheduled Deliveries',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      color: Colors.white)),
              Text(
                '${response.totalCustomers ?? 0} Cust - ${response.bottleQuantities?.fold<num>(0, (sum, item) => sum + (item.quantity ?? 0)) ?? 0} Units',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextStopCard(List<CustomerList> customerList) {
    final pendingCustomers =
        customerList.where((c) => c.deliveryStatus == "pending").toList();
    final firstPending =
        pendingCustomers.isNotEmpty ? pendingCustomers[0] : null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.2,
      width: double.infinity,
      decoration: BoxDecoration(
          color: const Color(0xFF083663).withAlpha(150),
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.only(top: 12, left: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Next Stop',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                    color: Colors.white)),
            if (firstPending != null)
              GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            CustomerListScreen(customerList: customerList))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(firstPending.name ?? "",
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.white)),
                        const SizedBox(height: 5),
                        Text('Distance: ${firstPending.distanceKm ?? ""} km',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.white)),
                        const SizedBox(height: 5),
                        Text('Phone: ${firstPending.mobile ?? ""}',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.white)),
                        const SizedBox(height: 5),
                        Text('Status: ${firstPending.deliveryStatus ?? ""}',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.white)),
                      ],
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 18),
                  ],
                ),
              )
            else
              const Text("No pending deliveries",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryReportCard(
      BuildContext context, HomeScreenResponse response) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const DeliveryReport())),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.1,
        width: double.infinity,
        decoration: BoxDecoration(
            color: const Color(0xFF083663).withAlpha(150),
            borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.only(top: 12, left: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Delivery Report',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      color: Colors.white)),
              Text(
                '${response.deliveredCustomers?.length ?? 0} Delivered / ${response.totalCustomers ?? 0} Total Cust',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReturnsCard(BuildContext context, HomeScreenResponse response) {
    final totalReturnQuantity = response.returns?.fold<num>(
            0,
            (sum, c) =>
                sum +
                (c.returns?.fold<num>(0, (s, i) => s + (i.quantity ?? 0)) ??
                    0)) ??
        0;
    final totalPCQuantity = response.returns?.fold<num>(
            0,
            (sum, c) =>
                sum +
                (c.returns?.fold<num>(
                        0,
                        (s, i) =>
                            s +
                            (i.bottleName == 'PC' ? (i.quantity ?? 0) : 0)) ??
                    0)) ??
        0;
    final totalPETQuantity = response.returns?.fold<num>(
            0,
            (sum, c) =>
                sum +
                (c.returns?.fold<num>(
                        0,
                        (s, i) =>
                            s +
                            (i.bottleName == 'PET' ? (i.quantity ?? 0) : 0)) ??
                    0)) ??
        0;

    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const Returns())),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.18,
        width: double.infinity,
        decoration: BoxDecoration(
            color: const Color(0xFF083663).withAlpha(150),
            borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.only(top: 12, left: 12, right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Returns',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      color: Colors.white)),
              const SizedBox(height: 4),
              Text('$totalReturnQuantity Bottles Returned',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      color: Colors.black)),
              Text(
                  'PC: $totalPCQuantity Bottles | PET: $totalPETQuantity Units',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      color: Colors.black)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialOverviewCard(HomeScreenResponse response) {
    final totalSales = response.financialOverview?.fold<double>(
            0,
            (s, i) =>
                s + (double.tryParse(i.amount?.toString() ?? '0') ?? 0)) ??
        0;

    return Card(
      shadowColor: Colors.blueGrey,
      elevation: 8,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF083663).withAlpha(150)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Sales: ',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins',
                                color: Colors.white)),
                        Text('${totalSales.toStringAsFixed(2)}/-',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.black)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: response.financialOverview?.isNotEmpty == true
                        ? response.financialOverview!
                            .map((item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                          item.paymentMode?.toUpperCase() ??
                                              'Unknown',
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              fontFamily: 'Poppins',
                                              color: Colors.black)),
                                      Text('${item.amount ?? 0}/-',
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Poppins',
                                              color: Color(0xFF083663))),
                                    ],
                                  ),
                                ))
                            .toList()
                        : [
                            const Text('No financial data',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Poppins',
                                    color: Colors.black))
                          ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleInventoryCard(HomeScreenResponse response) {
    log("response.vehicleInventorySummary: ${response.vehicleInventorySummary}");
    if (response.vehicleInventorySummary == null) {
      totalUnits = response.bottleQuantities
              ?.fold<num>(0, (s, i) => s + (i.quantity ?? 0)) ??
          0;
      totalDelivered = 0;
      totalRemaining = totalUnits;
      print("totalUnits");
      print(totalUnits.toString());

      return Card(
        shadowColor: Colors.blueGrey,
        elevation: 8,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF083663).withAlpha(150)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                      'Total Units/Remaining: $totalUnits/$totalRemaining',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Poppins',
                          color: Colors.black)),
                ),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: response.bottleQuantities?.isNotEmpty == true
                          ? (response.bottleQuantities!
                                ..sort((a, b) => (a.sort_order ?? 0)
                                    .compareTo(b.sort_order ?? 0)))
                              .where((i) => (i.quantity ?? 0) > 0)
                              .map((i) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(i.bottleName ?? 'Unknown',
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Poppins',
                                                color: Colors.black)),
                                        Text('${i.quantity ?? 0} units',
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: 'Poppins',
                                                color: Color(0xFF083663))),
                                      ],
                                    ),
                                  ))
                              .toList()
                          : [
                              const Text('No inventory data',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Poppins',
                                      color: Colors.black))
                            ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      totalUnits = response.vehicleInventorySummary?.totalUnits ?? 0;
      totalDelivered = response.vehicleInventorySummary?.totalSalesUnits ?? 0;
      totalRemaining = totalUnits;

      return Card(
        shadowColor: Colors.blueGrey,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF083663).withAlpha(150),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header - Total Units / Remaining
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 6),
                  child: Builder(
                    builder: (context) {
                      totalUnits =
                          response.vehicleInventorySummary?.totalUnits ?? 0;
                      totalDelivered =
                          response.vehicleInventorySummary?.totalSalesUnits ??
                              0;
                      totalRemaining = totalUnits - totalDelivered;

                      if (totalRemaining < 0) {
                        totalRemaining = 0;
                      }

                      return Text(
                        'Total Units / Remaining: $totalRemaining / $totalUnits',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),

                // Remaining Inventory Section

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Builder(
                          builder: (context) {
                            final bottlesInv =
                                response.vehicleInventorySummary?.bottlesInv ??
                                    [];

                            if (bottlesInv.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            // Filter bottles where units > 1
                            final filteredBottles = bottlesInv.where((bottle) {
                              return (bottle.units ?? 0) > 0;
                            }).toList();

                            // Optional: sort the filtered list (if sort_order still matters)
                            filteredBottles.sort(
                              (a, b) => (a.sort_order ?? 999)
                                  .compareTo(b.sort_order ?? 999),
                            );

                            // If no bottle has units > 1 → show nothing (or optional message)
                            if (filteredBottles.isEmpty) {
                              return const SizedBox.shrink();
                              // Alternative (uncomment if you want feedback):
                              // return const Padding(
                              //   padding: EdgeInsets.symmetric(vertical: 16),
                              //   child: Center(
                              //     child: Text(
                              //       'No bottles with more than 1 unit',
                              //       style: TextStyle(fontSize: 14, color: Colors.grey),
                              //     ),
                              //   ),
                              // );
                            }

                            return Column(
                              children: filteredBottles.map((bottleInv) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Text(
                                          bottleInv.bottleName ??
                                              'Unknown Bottle',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: 'Poppins',
                                            color: Colors.black87,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          '${bottleInv.units ?? 0}/${totalUnits} units', // or '3' if you want hardcoded
                                          textAlign: TextAlign.end,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Poppins',
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Delivered Section
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 6),
                  child: Text(
                    'Total Units Delivered: ${response.vehicleInventorySummary?.totalSalesUnits ?? 0}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: Colors.white,
                    ),
                  ),
                ),

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delivered Bottles',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: Color(0xFF083663),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (context) {
                            final deliveredList = response
                                    .vehicleInventorySummary?.bottles
                                    ?.where((b) => (b.units ?? 0) > 0)
                                    .toList() ??
                                [];

                            if (deliveredList.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: Text(
                                    'No deliveries yet',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Poppins',
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Column(
                              children: deliveredList.map((b) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          b.bottleName ?? 'Unknown',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: 'Poppins',
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${b.units ?? 0} units',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Poppins',
                                          color: Color(0xFF083663),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildCenteredButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity * 0.3,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: Colors.black87),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  // MARK: - Location
  Future<void> getCurrentLatLong() async {
    if (_isLocationFetching) return;
    _isLocationFetching = true;

    print(("vehicleLoadId"));
    print(vehicleLoadId);

    // final prefs = await SharedPreferences.getInstance();
    token = PreferenceManager.getStringValue(key: "token") ?? "";

    try {
      Position position = await getCurrentLocation();
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });

      context
          .read<HomeScreenCubit>()
          .nearestCustomer(token, latitude.toString(), longitude.toString());
      // context.read<HomeScreenCubit>().getHomeScreen(token, vehicleLoadId);
    } catch (e) {
      // context.read<HomeScreenCubit>().getHomeScreen(token, vehicleLoadId);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Location error: $e')));
    } finally {
      _isLocationFetching = false;
    }
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied)
        throw Exception('Permission denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permission permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }
}
