

import 'package:equatable/equatable.dart';

import '../api_services/response_status.dart';

enum HomeScreenStatus{
  initial,
  homeStatusLoading,
  homeStatusSuccess,
  homeStatusError ,
  customerListLoading,
  customerListSuccess,
  customerListError,

  endTripLoading,
  endTripSuccess,
  endTripError

}

class HomeScreenState extends Equatable{
   final HomeScreenStatus status;
   final ResponseStatus ? responseData;
   final ErrorStatus? errorStatus;
   final String? error;

   const HomeScreenState({
     this.status = HomeScreenStatus.initial,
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

   HomeScreenState copyWith({
     HomeScreenStatus? status,
     ResponseStatus? responseData,
     ErrorStatus? errorStatus,
     String? error,
}){
     return HomeScreenState(
       status: status ?? this.status,
       responseData: responseData ?? this.responseData,
       errorStatus: errorStatus ?? this.errorStatus,
       error: error ?? this.error,
     );
   }
}