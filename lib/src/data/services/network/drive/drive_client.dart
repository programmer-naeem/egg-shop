import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/retrofit.dart';

part 'drive_client.g.dart';

/// The few Google Drive calls a one-file backup needs.
/// https://developers.google.com/workspace/drive/api/reference/rest/v3
@RestApi(baseUrl: 'https://www.googleapis.com')
abstract class DriveClient {
  factory DriveClient(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _DriveClient;

  @GET('/drive/v3/files')
  Future<HttpResponse<dynamic>> searchFiles(
    @Header('Authorization') String authorization, {
    @Query('q') required String query,
    @Query('orderBy') required String orderBy,
    @Query('fields') String fields = 'files(id)',
  });

  @GET('/drive/v3/files/{id}?alt=media')
  @DioResponseType(ResponseType.bytes)
  Future<HttpResponse<List<int>>> downloadFile(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  @POST('/drive/v3/files?fields=id')
  Future<HttpResponse<dynamic>> createFile(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> metadata,
  );

  @PATCH('/upload/drive/v3/files/{id}?uploadType=media')
  Future<HttpResponse<dynamic>> uploadContent(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() String content, {
    @Header('Content-Type') String contentType = 'application/json',
  });
}
