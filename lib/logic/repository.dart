import 'dart:developer';

import 'package:delivery_person_app/logic/models/accept_response.dart';
import 'package:delivery_person_app/logic/models/home_screen_response.dart';
import 'package:delivery_person_app/logic/models/nearestcustomer.dart';
import 'package:delivery_person_app/logic/models/reject_response.dart';
import 'package:delivery_person_app/logic/models/vehicle_loading_request.dart';
import 'package:dio/dio.dart';

import 'api_services/api_service.dart';
import 'api_services/response_status.dart';
import 'models/endtrip.dart';
import 'models/signUp_response.dart';
import 'models/signin_response.dart';

class DeliveryPersonRepository {
  Future<ResponseStatus> signUp(Map<String, dynamic> signUpDetails) async {
    print(signUpDetails.toString());

    try {
      final response = await ApiService().sendRequest.post(
            // SIGNUPHONE,
            "",
            data: signUpDetails,
          );
      print(signUpDetails);
      return ResponseStatus(
          statusCode: response.statusCode,
          responseData: SignUpResponse.fromJson(response.data));
    } on DioException catch (e) {
      print(e.toString());
      throw ErrorStatus(
          message: e.response!.data['message'], code: e.response!.statusCode);
    } on Exception catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  Future<ResponseStatus> signIn(Map<String, dynamic> signInDetails) async {
    print(signInDetails.toString());

    try {
      final response = await ApiService().sendRequest.post(
            // SIGNINHONE,
            "/api/v1/drivers/login",
            data: signInDetails,
          );
      print(signInDetails);
      return ResponseStatus(
          statusCode: response.statusCode,
          responseData: SignInResponse.fromJson(response.data));
    } on DioException catch (e) {
      print(e.toString());
      throw ErrorStatus(
          message: e.response!.data['message'], code: e.response!.statusCode);
    } on Exception catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  Future<ResponseStatus> vehicleLoadingRequest(
      String date, String token) async {
    print("token:${token.toString()}");
    print("date:${date.toString()}");

    try {
      final response = await ApiService().sendRequest.get(
            "/api/v1/vehicle_load/by-date",
            queryParameters: {
              "date": date.toString(),
            },
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            ),
          );

      print(token.toString());
      return ResponseStatus(
          statusCode: response.statusCode,
          responseData: VehicleLoadingRequestResponse.fromJson(response.data));
    } on DioException catch (e) {
      print(e.toString());
      throw ErrorStatus(
          message: "Error in getting vehical requests",
          code: e.response!.statusCode);
    } on Exception catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  Future<ResponseStatus> acceptStatus(
      String status, String token, String vehicleLoadId) async {
    print("status:${status.toString()}");
    print("token:${token.toString()}");

    try {
      final response = await ApiService().sendRequest.patch(
            "/api/v1/vehicle_load/$vehicleLoadId/status",
            data: {
              "status": status, // should be either "accepted" or "rejected"
            },
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            ),
          );

      return ResponseStatus(
        statusCode: response.statusCode,
        responseData: AcceptResponse.fromJson(response.data),
      );
    } on DioException catch (e) {
      throw ErrorStatus(
        message: e.response?.data['message'] ?? "Unknown error",
        code: e.response?.statusCode,
      );
    } on Exception catch (e) {
      rethrow;
    }
  }

  Future<ResponseStatus> rejectStatus(String status, String token,
      String vehicleLoadingInfoId, String reason) async {
    print("status:${status.toString()}");
    print("token:${token.toString()}");

    try {
      final response = await ApiService().sendRequest.patch(
            "/api/v1/vehicle_load/$vehicleLoadingInfoId/status",
            data: {
              "status": status, // should be either "accepted" or "rejected"
              "reason": reason
            },
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            ),
          );

      return ResponseStatus(
        statusCode: response.statusCode,
        responseData: RejectResponse.fromJson(response.data),
      );
    } on DioException catch (e) {
      throw ErrorStatus(
        message: e.response?.data['message'] ?? "Unknown error",
        code: e.response?.statusCode,
      );
    } on Exception catch (e) {
      rethrow;
    }
  }

  Future<ResponseStatus> getHomeScreen(
      String token, String loadingInfoId) async {
    try {
      final response = await ApiService().sendRequest.get(
            "/api/v1/vehicle_load/dash?id=$loadingInfoId",
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            ),
          );

      log(" =====================>  ${response.realUri} $token");
      // log(response.data.toString());

      return ResponseStatus(
        statusCode: response.statusCode,
        responseData: HomeScreenResponse.fromJson(response.data),
      );
    } on DioException catch (e) {
      log(" =====================> ${e.response?.realUri} $token");

      throw ErrorStatus(
        message: e.response?.data['message'] ?? "Unknown error",
        code: e.response?.statusCode,
      );
    } on Exception catch (e) {
      rethrow;
    }
  }

  Future<ResponseStatus> nearestCustomer(
      String token, String lat, String long) async {
    try {
      final response = await ApiService(token: token).sendRequest.get(
            "/api/v1/drivers/nearest-customers?latitude=${lat}&longitude=${long}",
            // "/api/v1/drivers/nearest-customers?latitude=28.6351261&longitude=77.4043802",
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            ),
          );

      return ResponseStatus(
        statusCode: response.statusCode,
        responseData: NearestCustomerListResponse.fromJson(response.data),
      );
    } on DioException catch (e) {
      throw ErrorStatus(
        message: e.response?.data['message'] ?? "Unknown error",
        code: e.response?.statusCode,
      );
    } on Exception catch (e) {
      rethrow;
    }
  }

  Future<ResponseStatus> endTrip(
      String token, Map<String, dynamic> tripDetails) async {
    try {
      log("response.data: ${tripDetails} $token");
      final response = await ApiService(token: token).sendRequest.post(
            "/api/v1/delivery/end-trip",
            data: tripDetails,
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            ),
          );

      return ResponseStatus(
        statusCode: response.statusCode,
        responseData: EndTripResponse.fromJson(response.data),
      );
    } on DioException catch (e) {
      throw ErrorStatus(
        message: e.response?.data['message'] ?? "Unknown error",
        code: e.response?.statusCode,
      );
    } on Exception catch (e) {
      rethrow;
    }
  }
}

//http://143.110.188.157:5500/api/v1/vehicle_load/by-date?date=2025-05-14
