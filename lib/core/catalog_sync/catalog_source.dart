import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import 'catalog_manifest.dart';

typedef ProgressCallback = void Function(int received, int total);

/// Sorgente remota del catalogo (astratta per poterla sostituire nei test).
abstract interface class CatalogSource {
  Future<CatalogManifest> fetchManifest();

  /// Scarica il file compresso del catalogo in [dest].
  Future<void> download(CatalogManifest manifest, File dest, {ProgressCallback? onProgress});
}

/// Catalogo pubblicato come asset di una release GitHub.
class HttpCatalogSource implements CatalogSource {
  HttpCatalogSource({required this.manifestUri, required String userAgent, Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              headers: {'User-Agent': userAgent},
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(minutes: 5),
            ));

  final Uri manifestUri;
  final Dio _dio;

  @override
  Future<CatalogManifest> fetchManifest() async {
    // GitHub serve gli asset come application/octet-stream: si decodifica a mano.
    final response = await _dio.getUri<String>(
      manifestUri,
      options: Options(responseType: ResponseType.plain),
    );
    return CatalogManifest.fromJson(jsonDecode(response.data!) as Map<String, dynamic>);
  }

  @override
  Future<void> download(CatalogManifest manifest, File dest, {ProgressCallback? onProgress}) async {
    await _dio.downloadUri(
      manifestUri.resolve(manifest.file),
      dest.path,
      deleteOnError: true,
      onReceiveProgress: (received, total) =>
          onProgress?.call(received, total > 0 ? total : manifest.sizeBytes),
    );
  }
}
