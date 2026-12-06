import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef StubResponder = FutureOr<ResponseBody> Function(RequestOptions options);

/// Fake HTTP layer: lets data-source tests run the REAL Dio code path
/// (query params, JSON decoding, status handling) with no network.
class StubAdapter implements HttpClientAdapter {
  StubAdapter(this.responder);

  final StubResponder responder;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

class StubbedDio {
  StubbedDio(this.dio, this.adapter);

  final Dio dio;
  final StubAdapter adapter;

  RequestOptions get lastRequest => adapter.requests.last;
}

StubbedDio stubDio(StubResponder responder) {
  final adapter = StubAdapter(responder);
  final dio = Dio()..httpClientAdapter = adapter;
  return StubbedDio(dio, adapter);
}

ResponseBody jsonBody(Object data, {int status = 200}) => ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// A responder that fails the way a real network would.
DioException dioFailure(RequestOptions o, DioExceptionType type, {Object? error}) =>
    DioException(requestOptions: o, type: type, error: error);
