
import 'dart:math';

import 'package:delivery_person_app/logic/repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api_services/response_status.dart';
import '../states/delivery_person_state.dart';

class DeliveryPersonCubit extends Cubit<DeliveryPersonState>{
  final DeliveryPersonRepository repository;


  DeliveryPersonCubit(this.repository):super(const DeliveryPersonState());

  Future<void> signUp(Map<String,dynamic> signUpDetails) async{
    emit(state.copyWith(status: DeliveryPersonStatus.signUpLoading));
    try{
      ResponseStatus response = await repository.signUp(signUpDetails);
      emit(state.copyWith(
          status: DeliveryPersonStatus.signUpSuccess,
          responseData: response
      ));
    } on ErrorStatus catch(errorStatus){
      emit(
        state.copyWith(
          status: DeliveryPersonStatus.signUpError,
          error: e.toString(),
          errorStatus: null,
        )
      );
    }

  }

  Future<void> signIn(Map<String,dynamic> signInDetails) async{
    emit(state.copyWith(status: DeliveryPersonStatus.signInLoading));
    try{
      ResponseStatus response = await repository.signIn(signInDetails);
      emit(state.copyWith(
          status: DeliveryPersonStatus.signInSuccess,
          responseData: response
      ));
    } on ErrorStatus catch(errorStatus){
      emit(
          state.copyWith(
            status: DeliveryPersonStatus.signInError,
            error: errorStatus.toString(),
            errorStatus: null,
          ),
      );
    }
  }

  Future<void> vehicleLoadingRequest(String date,String token,) async{
    emit(state.copyWith(status: DeliveryPersonStatus.vehicleLoadingRequestLoading));
    try{
      ResponseStatus response = await repository.vehicleLoadingRequest(date,token);
      emit(state.copyWith(
          status: DeliveryPersonStatus.vehicleLoadingRequestSuccess,
          responseData: response
      ));
    } on ErrorStatus catch(errorStatus){
      emit(
          state.copyWith(
            status: DeliveryPersonStatus.vehicleLoadingRequestError,
            error: errorStatus.toString(),
            errorStatus: null,
          )
      );
    }
  }

  Future<void> acceptStatus(String status,String token, String vehicleLoadId) async{
    emit(state.copyWith(
        status: DeliveryPersonStatus.acceptStatusLoading,
    ));
    try{
      ResponseStatus response = await repository.acceptStatus(status,token, vehicleLoadId);
      emit(state.copyWith(
          status: DeliveryPersonStatus.acceptStatusSuccess,
          responseData: response
      ));
    } on ErrorStatus catch(errorStatus){
      emit(
          state.copyWith(
            status: DeliveryPersonStatus.acceptStatusError,
            error: errorStatus.toString(),
            errorStatus: null,
          )
      );
    }
    catch (e) {
      emit(state.copyWith(
          status: DeliveryPersonStatus.acceptStatusError,
          error: e.toString(),
          errorStatus: null));
    }

  }

  Future<void> rejectStatus(String status,String token, String vehicleLoadingInfoId, String reason) async{
    emit(state.copyWith(
      status: DeliveryPersonStatus.rejectStatusLoading,
    ));
    try{
      ResponseStatus response = await repository.rejectStatus(status, token, vehicleLoadingInfoId, reason);
      emit(state.copyWith(
          status: DeliveryPersonStatus.rejectStatusSuccess,
          responseData: response
      ));
    } on ErrorStatus catch(errorStatus){
      emit(
          state.copyWith(
            status: DeliveryPersonStatus.rejectStatusError,
            error: errorStatus.toString(),
            errorStatus: null,
          )
      );
    }
    catch (e) {
      emit(state.copyWith(
          status: DeliveryPersonStatus.rejectStatusError,
          error: e.toString(),
          errorStatus: null));
    }

  }

  Future<void> getHomeScreen(String token, String loadingInfoId) async {
    emit(state.copyWith(
      status: DeliveryPersonStatus.homeStatusSuccess,
    ));
    try{
      ResponseStatus response = await repository.getHomeScreen(token, loadingInfoId);
      emit(state.copyWith(
          status: DeliveryPersonStatus.homeStatusSuccess,
          responseData: response
      ));
    } on ErrorStatus catch(errorStatus){
      emit(
          state.copyWith(
            status: DeliveryPersonStatus.homeStatusError,
            error: errorStatus.toString(),
            errorStatus: null,
          )
      );
    }
  }

}