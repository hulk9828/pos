import 'dart:developer';

import 'package:delivery_person_app/logic/repository.dart';
import 'package:delivery_person_app/logic/states/home_screen_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api_services/response_status.dart';
import '../states/delivery_person_state.dart';

class HomeScreenCubit extends Cubit<HomeScreenState> {
  final DeliveryPersonRepository repository;

  HomeScreenCubit(this.repository) : super(const HomeScreenState());

  Future<void> getHomeScreen(String token, String loadingInfoId) async {
    emit(state.copyWith(
      status: HomeScreenStatus.homeStatusLoading,
    ));
    try {
      ResponseStatus response =
          await repository.getHomeScreen(token, loadingInfoId);
      emit(state.copyWith(
          status: HomeScreenStatus.homeStatusSuccess, responseData: response));
    } on ErrorStatus catch (errorStatus) {
      emit(state.copyWith(
        status: HomeScreenStatus.homeStatusError,
        error: errorStatus.toString(),
        errorStatus: null,
      ));
    } catch (e) {
      log("state.responseData?.responseData: : $e");
      emit(state.copyWith(
          status: HomeScreenStatus.homeStatusError,
          error: e.toString(),
          errorStatus: null));
    }
  }

  Future<void> nearestCustomer(String token, String lat, String long) async {
    emit(state.copyWith(
      status: HomeScreenStatus.customerListLoading,
    ));
    try {
      ResponseStatus response =
          await repository.nearestCustomer(token, lat, long);
      log("state.responseData?.responseData: : $response");
      emit(state.copyWith(
          status: HomeScreenStatus.customerListSuccess,
          responseData: response));
    } on ErrorStatus catch (errorStatus) {
      emit(state.copyWith(
        status: HomeScreenStatus.customerListError,
        error: errorStatus.toString(),
        errorStatus: null,
      ));
    } catch (e) {
      log("state.responseData?.responseData: : $e");
      emit(state.copyWith(
          status: HomeScreenStatus.customerListError,
          error: e.toString(),
          errorStatus: null));
    }
  }

  Future<void> endTrip(
    String token,
    Map<String, dynamic> tripDetails,
  ) async {
    emit(state.copyWith(
      status: HomeScreenStatus.endTripLoading,
    ));

    try {
      ResponseStatus response = await repository.endTrip(token, tripDetails);

      emit(state.copyWith(
        status: HomeScreenStatus.endTripSuccess,
        responseData: response,
      ));
    } on ErrorStatus catch (errorStatus) {
      emit(state.copyWith(
        status: HomeScreenStatus.endTripError,
        errorStatus: errorStatus, // ✅ store object
        error: null, // optional (clear old string error)
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeScreenStatus.endTripError,
        errorStatus: ErrorStatus(
          message: e.toString(),
        ), // ✅ keep error type consistent
        error: null,
      ));
    }
  }
}
