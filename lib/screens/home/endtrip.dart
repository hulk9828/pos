import 'dart:convert';
import 'dart:developer';

import 'package:delivery_person_app/logic/cubits/home_screen_cubit.dart';
import 'package:delivery_person_app/logic/states/home_screen_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/models/endtrip.dart';
import '../../logic/models/home_screen_response.dart';
import '../../utils/custom_widgets.dart';
import '../../utils/preference_manager.dart';
import '../bottomNavigation/bottom_navigation_bar.dart';

class EndTripScreen extends StatefulWidget {
  HomeScreenResponse homeScreenResponse = HomeScreenResponse();

  EndTripScreen({super.key, required this.homeScreenResponse});

  @override
  State<EndTripScreen> createState() => _EndTripScreenState();
}

class _EndTripScreenState extends State<EndTripScreen> {
  final cashController = TextEditingController();
  final bottleRemainingController = TextEditingController();
  final bottleReturnedController = TextEditingController();
  String vehicleLoadInfoId = "";

  double totalCash = 0.0;
  num totalUnits = 0;
  num totalRemaining = 0;
  String token = "";
  num totalReturns = 0;
  num totalDelivered = 0;
  dynamic riyalPng;

  @override
  void initState() {
    print("Home Response");
    print(jsonEncode(widget.homeScreenResponse));

    getValues();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF083663),
        title: const Text(
          'End Trip',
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
      body: widget.homeScreenResponse.vehicleInventorySummary == null
          ? Center(
              child: Text(
                'No trip to end',
                style: TextStyle(color: Colors.black),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  commonText("Bottle Remaining"),
                  SizedBox(
                    height: 20,
                  ),
                  commonText(bottleRemainingController.text),
                  // commonTextField(
                  //     bottleRemainingController,
                  //     TextInputType.text,
                  //     false,
                  //         () {},
                  //     Icon(
                  //       Icons.align_vertical_bottom,
                  //       color: Color(0xFF083663),
                  //       size: 22,
                  //     ),
                  //     null,
                  //     "abc@mail.com"),
                  SizedBox(
                    height: 20,
                  ),

                  commonText("Bottle Return"),
                  SizedBox(
                    height: 20,
                  ),
                  commonText(bottleReturnedController.text),
                  // commonTextField(
                  //     bottleReturnedController,
                  //     TextInputType.text,
                  //     false,
                  //         () {},
                  //     Icon(
                  //       Icons.align_vertical_bottom,
                  //       color: Color(0xFF083663),
                  //       size: 22,
                  //     ),
                  //     null,
                  //     "abc@mail.com"),
                  SizedBox(
                    height: 20,
                  ),

                  commonText("Total Cash"),
                  SizedBox(
                    height: 20,
                  ),
                  commonTextField(
                      cashController,
                      TextInputType.text,
                      false,
                      () {},
                      Image.asset(
                        "assets/images/rs.png",
                        scale: 3,
                      ),
                      null,
                      "0"),
                  SizedBox(
                    height: 20,
                  ),

                  BlocConsumer<HomeScreenCubit, HomeScreenState>(
                    listener: (context, state) {
                      if (state.status == HomeScreenStatus.endTripSuccess) {
                        EndTripResponse endTripResponse =
                            state.responseData?.responseData as EndTripResponse;
                        showToast(
                            message: endTripResponse.message.toString() ?? "");
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return Bottombar(
                                loadId: "",
                              );
                            },
                          ),
                          (route) => false,
                        );
                      }
                      if (state.status == HomeScreenStatus.endTripError) {
                        showToast(
                            message: state.errorStatus?.message.toString() ??
                                "Something went wrong \nPlease try again later");
                      }
                    },
                    builder: (context, state) {
                      return Center(
                        child: state.status == HomeScreenStatus.endTripLoading
                            ? Center(
                                child: CircularProgressIndicator(),
                              )
                            : ElevatedButton(
                                onPressed: () {
                                  if (cashController.text.isEmpty) {
                                    showToast(message: "Please enter cash");
                                  } else {
                                    Map<String, dynamic> tripDetails = {
                                      "remainingBottles": totalRemaining,
                                      "totalReturnBottles": totalReturns,
                                      "totalCashCollected": cashController.text,
                                      "vehicleLoadInfoId": vehicleLoadInfoId
                                    };
                                    print("Trip details");
                                    print(tripDetails);
                                    context
                                        .read<HomeScreenCubit>()
                                        .endTrip(token, tripDetails);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFDC664A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 100, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text(
                                  'End Trip',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> getValues() async {
    riyalPng = await rootBundle.load('assets/images/rs.png');
    if (widget.homeScreenResponse.financialOverview?.length != 0) {
      totalCash = widget.homeScreenResponse.financialOverview
              ?.where((item) => item.paymentMode?.toLowerCase() == 'cash')
              .fold<double>(
                0,
                (sum, item) =>
                    sum +
                    (double.tryParse(item.amount?.toString() ?? '0') ?? 0),
              ) ??
          0;
    }
    if (widget.homeScreenResponse.vehicleInventorySummary != null) {
      log("widget.homeScreenResponse.vehicleInventorySummary: ${widget.homeScreenResponse.vehicleInventorySummary?.toJson()} sdff");
      totalUnits =
          widget.homeScreenResponse.vehicleInventorySummary?.totalUnits ?? 0;
      totalDelivered =
          widget.homeScreenResponse.vehicleInventorySummary?.totalSalesUnits ??
              0;
      totalRemaining = totalUnits;
    }
    if (widget.homeScreenResponse.returns?.length != 0) {
      totalReturns = widget.homeScreenResponse.returns?.fold<num>(
            0,
            (sum, customer) =>
                sum +
                (customer.returns?.fold<num>(
                      0,
                      (innerSum, item) => innerSum + (item.quantity ?? 0),
                    ) ??
                    0),
          ) ??
          0;
    }
    token = PreferenceManager.getStringValue(key: "token") ?? "";
    cashController.text = totalCash.toString();
    bottleRemainingController.text = totalUnits.toString();
    bottleReturnedController.text = totalReturns.toString();
    vehicleLoadInfoId =
        await PreferenceManager.getStringValue(key: "current_load_id") ?? '';

    print("All values");
    print(totalCash.toString());
    print(totalRemaining.toString());
    print(vehicleLoadInfoId.toString());
    print(totalUnits.toString());
    print(totalDelivered.toString());
    setState(() {});
  }
}
