import 'package:delivery_person_app/logic/api_services/shared_preference.dart';
import 'package:delivery_person_app/logic/cubits/home_screen_cubit.dart';
import 'package:delivery_person_app/logic/models/vehicle_loading_request.dart';
import 'package:delivery_person_app/logic/states/home_screen_state.dart';
import 'package:delivery_person_app/screens/home/popup/reject_reason_popup.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../logic/cubits/delivery_person_cubit.dart';
import '../../logic/states/delivery_person_state.dart';
import '../../utils/custom_widgets.dart';
import '../../utils/preference_manager.dart';
import '../bottomNavigation/bottom_navigation_bar.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String token = "";
  List bottleList = [];
  List pendingData = [];
  bool isLoading = true;
  bool isLoading1 = false;
  bool isLoading2 = false;
  String vehicleLoadingInfoId = "";
  List<VehicleList> vehicleList = [];
  num totalBottles = 0;

  @override
  void initState() {
    getToken();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF083663),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text(
            'Notification',
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
              color: Colors.white,
            ),
          ),
        ),
        body: BlocConsumer<DeliveryPersonCubit, DeliveryPersonState>(
          listener: (context, state) async {
            if (state.status ==
                DeliveryPersonStatus.vehicleLoadingRequestSuccess) {
              VehicleLoadingRequestResponse vehicleLoadingRequestResponse =
                  state.responseData?.responseData
                      as VehicleLoadingRequestResponse;
              if (vehicleLoadingRequestResponse.data?.length != 0) {
                vehicleList.addAll(vehicleLoadingRequestResponse.data ?? []);
                final pending = vehicleList
                    .where((e) => e.status?.toLowerCase() == 'pending')
                    .toList();

                if (pending.isNotEmpty) {
                  final VehicleList first = pending.first;
                  vehicleLoadingInfoId = first.vehicleLoadInfoId ?? '';
                  if (vehicleLoadingInfoId.isEmpty) {
                    showToast(message: "Invalid vehicle loading ID");
                    return;
                  }

                  bottleList = pending
                      .where((e) => e.bottleQuantities is Iterable<dynamic>)
                      .expand((e) => e.bottleQuantities as Iterable)
                      .toList();

                  showToast(
                    message: bottleList.isEmpty
                        ? "No Pending Delivery Found"
                        : "Pending Vehicle Loading Request Found",
                  );
                }
                totalBottles = bottleList.fold<num>(
                  0,
                  (sum, b) => sum + (b.quantity ?? 0),
                );

             await   PreferenceManager.insertValue(
                        key: "current_load_id",
                        value: vehicleLoadingRequestResponse
                            .data?[0].vehicleLoadInfoId
                            .toString()) ??
                    "";
              }
            }

            if (state.status == DeliveryPersonStatus.acceptStatusError ||
                state.status == DeliveryPersonStatus.rejectStatusError) {
              showToast(
                  message: state.errorStatus?.message.toString() ??
                      "Failed to accept request");
            }

            if (state.status == DeliveryPersonStatus.acceptStatusSuccess ||
                state.status == DeliveryPersonStatus.rejectStatusSuccess) {
              if (!mounted) return;
              showToast(message: "Vehicle Loading Request Accepted");
              await PreferenceManager.insertValue(key: "current_load_id", value: vehicleLoadingInfoId) ?? '';
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => Bottombar(loadId: vehicleLoadingInfoId)),
                (route) => false,
              );
            }
            if (state.status == DeliveryPersonStatus.rejectStatusSuccess) {
              if (!mounted) return;
              showToast(message: "Vehicle Loading Request Rejected");
              await PreferenceManager.insertValue(key: "current_load_id", value: vehicleLoadingInfoId) ?? '';
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => Bottombar(loadId: vehicleLoadingInfoId)),
                (route) => false,
              );
            }
          },
          builder: (context, state) {
            if (state.status ==
                DeliveryPersonStatus.vehicleLoadingRequestLoading) {
              return Center(
                child: CircularProgressIndicator(),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  Expanded(
                    child: bottleList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("No Delivery Found"),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: getToken,
                                  child: const Text("Refresh"),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: bottleList.length,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, i) {
                              final b = bottleList[i];
                              final name = b.bottle?.bottleName ?? "Unknown";
                              final qty = b.quantity ?? 0;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontFamily: "Poppins",
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF083663),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "$qty Bottles",
                                    style: const TextStyle(
                                      fontFamily: "Poppins",
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black45,
                                    ),
                                  ),
                                  const Divider(color: Colors.black),
                                ],
                              );
                            },
                          ),
                  ),
                  if (bottleList.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        "Total Bottles: $totalBottles",
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF083663),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  if (bottleList.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        state.status == DeliveryPersonStatus.rejectStatusLoading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: vehicleLoadingInfoId.isEmpty
                                    ? null
                                    : () async {
                                        final reason = await showDialog<String>(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (_) => RejectReasonPopup(),
                                        );
                                        if (reason != null &&
                                            reason.isNotEmpty) {
                                          BlocProvider.of<DeliveryPersonCubit>(
                                                  context)
                                              .rejectStatus('rejected', token,
                                                  vehicleLoadingInfoId, reason);
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 40, vertical: 12),
                                ),
                                child: const Text(
                                  "Reject",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontFamily: "Poppins"),
                                ),
                              ),
                        const SizedBox(width: 6),
                        state.status == DeliveryPersonStatus.acceptStatusLoading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: vehicleLoadingInfoId.isEmpty
                                    ? null
                                    : () =>
                                        BlocProvider.of<DeliveryPersonCubit>(
                                                context)
                                            .acceptStatus('accepted', token,
                                                vehicleLoadingInfoId),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 36, vertical: 12),
                                ),
                                child: const Text(
                                  "Confirm",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontFamily: "Poppins"),
                                ),
                              ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> getToken() async {
    token = await PreferenceManager.getStringValue(key: "token") ?? "";
    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    BlocProvider.of<DeliveryPersonCubit>(context)
        .vehicleLoadingRequest(date, token);
  }
}
