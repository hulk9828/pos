import 'package:delivery_person_app/logic/api_services/token_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:delivery_person_app/utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService({String? token}) {
    _instance._addTokenInterceptor(params: token);
    return _instance;
  }
// a2a08f29-65c3-4fa0-a9e0-a5c935089a40
  final Dio _dio = Dio();
  ApiService._internal() {
    _dio.options.baseUrl = ApiConstants.baseUrl;
    // _dio.options.baseUrl = 'http://143.110.188.157:5500';
    // _dio.options.baseUrl = BASEURL;
    // _dio.interceptors.add(PrettyDioLogger());
  }
// 25337
  _addTokenInterceptor({String? params}) {
    if (_dio.interceptors.isEmpty) {
      _dio.interceptors.add(TokenInterceptor(token: params));
    } else {
      _dio.interceptors.add(TokenInterceptor(token: params));
    }
  }

  Dio get sendRequest => _dio;
}
