import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proj/core/network/api_config.dart';
import 'package:proj/features/auth/data/datasource/auth_remote_datasource_impl.dart';
import 'package:proj/features/auth/data/models/login_request.dart';

void main() {
  test('login allows time for the server to send the OTP email', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.example.test/api/v1',
        receiveTimeout: ApiConfig.receiveTimeout,
      ),
    )..httpClientAdapter = adapter;

    final result = await AuthRemoteDataSourceImpl(dio).login(
      const LoginRequest(
        identifier: 'farmer@example.test',
        password: 'test-password',
      ),
    );

    expect(result.challengeId, 'test-challenge');
    expect(adapter.receiveTimeout, ApiConfig.authChallengeReceiveTimeout);
    dio.close(force: true);
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  Duration? receiveTimeout;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    receiveTimeout = options.receiveTimeout;
    return ResponseBody.fromString(
      '{"otp_required":true,"challenge_id":"test-challenge","destination":"f***@example.test"}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
