import 'package:delivery_person_app/logic/cubits/delivery_person_cubit.dart';
import 'package:delivery_person_app/logic/models/accept_response.dart';
import 'package:delivery_person_app/logic/models/reject_response.dart';
import 'package:delivery_person_app/logic/models/vehicle_loading_request.dart';
import 'package:delivery_person_app/logic/states/delivery_person_state.dart';
import 'package:delivery_person_app/screens/home/popup/reject_reason_popup.dart';
import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../bottomNavigation/bottom_navigation_bar.dart';

class DriverNoticePopup extends StatefulWidget {
  final String token;
  const DriverNoticePopup({super.key, required this.token});

  @override
  State<DriverNoticePopup> createState() => _DriverNoticePopupState();
}

class _DriverNoticePopupState extends State<DriverNoticePopup> {
  List bottleList = [];
  bool isLoading = true;          // start with true → loader
  bool isLoading1 = false;
  bool isLoading2 = false;
  String vehicleLoadingInfoId = "";

  @override
  void initState() {
    super.initState();
    _clearCurrentLoadId();
    _fetchTodayRequest();
  }

  Future<void> _fetchTodayRequest() async {
    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    BlocProvider.of<DeliveryPersonCubit>(context)
        .vehicleLoadingRequest(date, widget.token);
  }

  Future<void> _saveAndNavigate(String loadId) async {
    debugPrint("Navigating with loadId: $loadId");
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_load_id', loadId);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => Bottombar(loadId: loadId)),
          (route) => false,
    );
  }

  Future<void> _clearCurrentLoadId() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('current_load_id')) {
      await prefs.remove('current_load_id');
      debugPrint('Previous current_load_id removed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20),
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: EdgeInsets.zero,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(20),
          child: BlocConsumer<DeliveryPersonCubit, DeliveryPersonState>(
            listener: (context, state) {
              if (state.status == DeliveryPersonStatus.vehicleLoadingRequestLoading) {
                setState(() => isLoading = true);
                return;
              }

              if (state.status == DeliveryPersonStatus.vehicleLoadingRequestSuccess) {
                setState(() => isLoading = false);

                final dataList = state.responseData?.responseData.data is List
                    ? state.responseData!.responseData.data as List
                    : <dynamic>[];

                // 1. Any already-accepted / finished load → go straight to Bottombar
                final finished = dataList.where((e) =>
                e is VehicleList &&
                    {
                      'accepted',
                      'complete',
                      'delivered',
                      'completed'
                    }.contains(e.status?.toLowerCase())).toList();

                if (finished.isNotEmpty) {
                  final id = finished.first.vehicleLoadInfoId ?? '';
                  if (id.isNotEmpty) {
                    _saveAndNavigate(id);
                  } else {
                    showToast(message: "Invalid load ID for finished request");
                  }
                  return;
                }

                // 2. Pending load → keep dialog open
                final pending = dataList
                    .where((e) => e is VehicleList && e.status?.toLowerCase() == 'pending')
                    .toList();

                if (pending.isNotEmpty) {
                  final VehicleList first = pending.first;
                  vehicleLoadingInfoId = first.vehicleLoadInfoId ?? '';
                  if (vehicleLoadingInfoId.isEmpty) {
                    showToast(message: "Invalid vehicle loading ID");
                    return;
                  }

                  bottleList = pending
                      .where((e) =>
                  e != null && e.bottleQuantities is Iterable<dynamic>)
                      .expand((e) => e.bottleQuantities as Iterable)
                      .toList();

                  showToast(
                    message: bottleList.isEmpty
                        ? "No Pending Delivery Found"
                        : "Pending Vehicle Loading Request Found",
                  );
                  return;
                }

                // 3. No data at all → go to Bottombar with empty id
                _saveAndNavigate('');
                return;
              }

              // ---------- Errors ----------
              if (state.status == DeliveryPersonStatus.vehicleLoadingRequestError) {
                setState(() => isLoading = false);
                final msg = state.errorStatus?.message ?? state.error ?? "Error fetching data";
                showToast(context: context, message: msg);
                return;
              }

              // ---------- Accept / Reject ----------
              if (state.status == DeliveryPersonStatus.acceptStatusLoading) {
                setState(() => isLoading1 = true);
              }
              if (state.status == DeliveryPersonStatus.rejectStatusLoading) {
                setState(() => isLoading2 = true);
              }

              if (state.status == DeliveryPersonStatus.acceptStatusSuccess) {
                setState(() => isLoading1 = false);
                showToast(message: "Vehicle Loading Request Accepted");
                if (vehicleLoadingInfoId.isNotEmpty) _saveAndNavigate(vehicleLoadingInfoId);
              }
              if (state.status == DeliveryPersonStatus.rejectStatusSuccess) {
                setState(() => isLoading2 = false);
                showToast(message: "Request Rejected");
                _fetchTodayRequest(); // refresh list after reject
              }

              if (state.status == DeliveryPersonStatus.acceptStatusError) {
                setState(() => isLoading1 = false);
                showToast(message: state.error ?? "Failed to accept request");
              }
              if (state.status == DeliveryPersonStatus.rejectStatusError) {
                setState(() => isLoading2 = false);
                showToast(message: state.error ?? "Failed to reject request");
              }
            },
            builder: (context, state) {
              // -----------------------------------------------------------------
              // 1. Full-screen loader while fetching the request
              // -----------------------------------------------------------------
              if (isLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Color(0xFF083663)),
                  ),
                );
              }

              // -----------------------------------------------------------------
              // 2. If we are here → we have a pending request (dialog stays open)
              // -----------------------------------------------------------------
              final totalBottles = bottleList.fold<num>(
                0,
                    (sum, b) => sum + (b.quantity ?? 0),
              );

              return Column(
                children: [
                  const Text(
                    "Vehicle Loading Request",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF083663),
                      fontFamily: "Poppins",
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: bottleList.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("No Delivery Found"),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _fetchTodayRequest,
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
                        ElevatedButton(
                          onPressed: vehicleLoadingInfoId.isEmpty
                              ? null
                              : () async {
                            final reason = await showDialog<String>(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) =>  RejectReasonPopup(),
                            );
                            if (reason != null && reason.isNotEmpty) {
                              BlocProvider.of<DeliveryPersonCubit>(context)
                                  .rejectStatus(
                                  'rejected',
                                  widget.token,
                                  vehicleLoadingInfoId,
                                  reason);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 12),
                          ),
                          child: isLoading2
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                valueColor:
                                AlwaysStoppedAnimation(Colors.white)),
                          )
                              : const Text(
                            "Reject",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: "Poppins"),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: vehicleLoadingInfoId.isEmpty
                              ? null
                              : () => BlocProvider.of<DeliveryPersonCubit>(context)
                              .acceptStatus(
                              'accepted', widget.token, vehicleLoadingInfoId),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 36, vertical: 12),
                          ),
                          child: isLoading1
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                valueColor:
                                AlwaysStoppedAnimation(Colors.white)),
                          )
                              : const Text(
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
              );
            },
          ),
        ),
      ),
    );
  }
}