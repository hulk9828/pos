import 'package:dio/dio.dart';

class TokenInterceptor extends Interceptor{
  final String? token;

  TokenInterceptor({this.token});

  @override
  Future onRequest(RequestOptions options,RequestInterceptorHandler handler) async{
    if(token != null){
      options.headers["Authorization"] = "Bearer $token";
    }
    /* options.headers['Content-Type'] = 'application/json';
     options.headers['Content-Length'] = <calculated when request is sent>
     options.headers['User-Agent'] = 'PostmanRuntime/7.37.0';
     options.headers['Accept-Encoding'] = 'gzip,dflate,br';
     */
    options.headers["Connection"] = "Connection";

    return super.onRequest(options, handler);
  }

  @override
  Future onError(DioException err,ErrorInterceptorHandler handler) async{
    print("dio error");
    print("er");
    return super.onError(err, handler);
  }

  @override
  Future onResponse(Response response,ResponseInterceptorHandler handler) async{
    return super.onResponse(response, handler);
  }

}