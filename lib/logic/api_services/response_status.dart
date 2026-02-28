class ResponseStatus {
  final int? statusCode;
  final dynamic responseData;

  ResponseStatus({
    this.statusCode,
    this.responseData,
  });

  @override
  String toString() {
    return 'ResponseStatus(statusCode: $statusCode, responseData: $responseData)';
  }
}


class ErrorStatus {
  final String? message;
  final int? code;

  ErrorStatus({this.message, this.code});

  @override
  String toString() {
    return 'ErrorStatus(code: $code, message: $message)';
  }
}
