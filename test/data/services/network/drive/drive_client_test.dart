import 'package:dio/dio.dart';
import 'package:egg_shop/src/data/services/network/drive/drive_client.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [body] and keeps what was asked.
class _RecordingInterceptor extends Interceptor {
  _RecordingInterceptor(this.body);

  final Object body;
  late RequestOptions request;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    request = options;
    handler.resolve(
      Response(requestOptions: options, statusCode: 200, data: body),
    );
  }
}

void main() {
  (DriveClient, _RecordingInterceptor) clientReplying(Object body) {
    final recorder = _RecordingInterceptor(body);

    return (DriveClient(Dio()..interceptors.add(recorder)), recorder);
  }

  test('searches with the query escaped and the token in the header', () async {
    final (client, recorder) = clientReplying({'files': <Object>[]});
    await client.searchFiles(
      'Bearer t',
      query: "name = 'a b.json'",
      orderBy: 'createdTime',
    );

    final uri = recorder.request.uri;
    expect(uri.host, 'www.googleapis.com');
    expect(uri.path, '/drive/v3/files');
    expect(uri.queryParameters, {
      'q': "name = 'a b.json'",
      'orderBy': 'createdTime',
      'fields': 'files(id)',
    });
    expect(recorder.request.headers['Authorization'], 'Bearer t');
  });

  test('uploads the text as it is, as the content of the file', () async {
    final (client, recorder) = clientReplying({'id': 'f1'});
    await client.uploadContent('Bearer t', 'f1', '{"ডিম":1}');

    final request = recorder.request;
    expect(request.method, 'PATCH');
    expect(request.uri.path, '/upload/drive/v3/files/f1');
    expect(request.uri.queryParameters, {'uploadType': 'media'});
    expect(request.contentType, 'application/json');
    expect(request.data, '{"ডিম":1}');
  });

  test('downloads the content, not the description of the file', () async {
    final (client, recorder) = clientReplying(<int>[123, 125]);
    final response = await client.downloadFile('Bearer t', 'f1');

    expect(response.data, [123, 125]);
    expect(recorder.request.uri.queryParameters, {'alt': 'media'});
    expect(recorder.request.responseType, ResponseType.bytes);
  });
}
