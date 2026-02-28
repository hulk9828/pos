

import 'package:equatable/equatable.dart';

import '../api_services/response_status.dart';

enum DeliveryPersonStatus{
  initial,

  signUpLoading,
  signUpSuccess,
  signUpError,

  signInLoading,
  signInSuccess,
  signInError,

  vehicleLoadingRequestLoading,
  vehicleLoadingRequestSuccess,
  vehicleLoadingRequestError,

  acceptStatusLoading,
  acceptStatusSuccess,
  acceptStatusError,

  rejectStatusLoading,
  rejectStatusSuccess,
  rejectStatusError,

  homeStatusLoading,
  homeStatusSuccess,
  homeStatusError

}

class DeliveryPersonState extends Equatable{
   final DeliveryPersonStatus status;
   final ResponseStatus ? responseData;
   final ErrorStatus? errorStatus;
   final String? error;

   const DeliveryPersonState({
     this.status = DeliveryPersonStatus.initial,
     this.responseData,
     this.errorStatus,
     this.error
});

   @override
  List<Object?> get props => [
    status,
     responseData,
     errorStatus,
     error,
   ];

   DeliveryPersonState copyWith({
     DeliveryPersonStatus? status,
     ResponseStatus? responseData,
     ErrorStatus? errorStatus,
     String? error,
}){
     return DeliveryPersonState(
       status: status ?? this.status,
       responseData: responseData ?? this.responseData,
       errorStatus: errorStatus ?? this.errorStatus,
       error: error ?? this.error,
     );
   }
}