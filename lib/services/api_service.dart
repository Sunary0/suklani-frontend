// 📁 lib/services/api_service.dart
import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import '../helpers/auth_helper.dart';
import '../models/agen.dart';
import '../models/paket_umroh.dart';

class ApiService {
  // ====================================
  // ⚙️ KONFIGURASI DASAR
  // ====================================
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.10.7.35:8000/api', 
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.addAll([
      LogInterceptor(requestBody: true, responseBody: true, logPrint: (obj) => print('📡 $obj')),
      InterceptorsWrapper(onError: (DioException err, ErrorInterceptorHandler handler) async {
        final statusCode = err.response?.statusCode;
        if (statusCode == 401) {
          final reqOptions = err.requestOptions;
          final alreadyRetried = reqOptions.extra['retried'] == true;
          if (alreadyRetried) return handler.next(err);
          final newToken = await _refreshAccessToken();
          if (newToken != null) {
            _dio.options.headers[HttpHeaders.authorizationHeader] = 'Bearer $newToken';
            reqOptions.extra['retried'] = true;
            final cloneResp = await _dio.request(
              reqOptions.path,
              data: reqOptions.data,
              queryParameters: reqOptions.queryParameters,
              options: Options(
                method: reqOptions.method,
                headers: reqOptions.headers,
                responseType: reqOptions.responseType,
                contentType: reqOptions.contentType,
                followRedirects: reqOptions.followRedirects,
                validateStatus: reqOptions.validateStatus,
                receiveDataWhenStatusError: reqOptions.receiveDataWhenStatusError,
              ),
            );
            return handler.resolve(cloneResp);
          } else {
            await AuthHelper.clearAuth();
          }
        }
        handler.next(err);
      }),
    ]);

  // ====================================
  // 🔐 AUTH HEADER
  // ====================================
  static Future<void> _setAuthHeader() async {
    final token = await AuthHelper.getToken();
    if (token != null && token.isNotEmpty) {
      _dio.options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    } else {
      _dio.options.headers.remove(HttpHeaders.authorizationHeader);
    }
  }

  // ====================================
  // 🌐 UNIVERSAL METHODS
  // ====================================
  static Future<Response> get(String endpoint, {Map<String, dynamic>? query, bool public = false}) async {
    if (!public) await _setAuthHeader();
    return _dio.get(endpoint, queryParameters: query);
  }

  static Future<Response> post(String endpoint, {dynamic data, bool public = false}) async {
    if (!public) await _setAuthHeader();
    return _dio.post(endpoint, data: data);
  }

  static Future<Response> patch(String endpoint, {dynamic data}) async {
    await _setAuthHeader();
    return _dio.patch(endpoint, data: data);
  }

  static Future<Response> delete(String endpoint) async {
    await _setAuthHeader();
    return _dio.delete(endpoint);
  }

  // ====================================
  // 🧩 ERROR HANDLER
  // ====================================
  static void _handleError(dynamic e, {String? context}) {
    if (e is DioException) {
      print('❌ [$context] DioError: ${e.response?.statusCode} - ${e.message}');
      if (e.response?.data != null) print('🧾 Response: ${e.response?.data}');
    } else {
      print('❌ [$context] Unexpected: $e');
    }
  }

  // ====================================
  // 🔁 REFRESH TOKEN INTERNAL
  // ====================================
  static Future<String?> _refreshAccessToken() async {
    try {
      final refresh = await AuthHelper.getRefreshToken();
      if (refresh == null || refresh.isEmpty) return null;
      final plain = Dio();
      final refreshUrl = '${_dio.options.baseUrl}/token/refresh/';
      final res = await plain.post(refreshUrl, data: {'refresh': refresh});
      if (res.statusCode == 200 && res.data != null && res.data['access'] != null) {
        final newAccess = res.data['access'] as String;
        await AuthHelper.saveToken(newAccess);
        return newAccess;
      }
    } catch (e) {
      print('❌ [_refreshAccessToken] $e');
    }
    return null;
  }

  // ====================================
  // 🕋 PAKET UMROH
  // ====================================
  static Future<List<PaketUmroh>> fetchPaketList({bool public = true}) async {
    try {
      final res = await get('/paket-umroh/', public: public);
      final data = res.data;
      if (res.statusCode == 200) {
        if (data is List) return data.map((e) => PaketUmroh.fromJson(e)).toList();
        if (data is Map && data.containsKey('results')) return (data['results'] as List).map((e) => PaketUmroh.fromJson(e)).toList();
      }
    } catch (e) {
      _handleError(e, context: 'fetchPaketList');
    }
    return [];
  }

  static Future<PaketUmroh> fetchPaketById(int id) async {
    try {
      final res = await get('/paket-umroh/$id/', public: true);
      if (res.statusCode == 200) return PaketUmroh.fromJson(res.data);
    } catch (e) {
      _handleError(e, context: 'fetchPaketById');
    }
    throw Exception('Gagal fetch paket $id');
  }

  // ====================================
  // 🧑‍💼 AGEN
  // ====================================
  static Future<List<Map<String, dynamic>>> fetchAgenList() async {
    try {
      final res = await get('/agen/');
      final data = res.data;
      if (res.statusCode == 200) {
        if (data is List) return List<Map<String, dynamic>>.from(data);
        if (data is Map && data.containsKey('results')) return List<Map<String, dynamic>>.from(data['results']);
      }
    } catch (e) {
      _handleError(e, context: 'fetchAgenList');
    }
    return [];
  }

  static Future<Agen> fetchAgenById(int id) async {
    try {
      final res = await get('/agen/$id/');
      if (res.statusCode == 200) return Agen.fromJson(res.data);
    } catch (e) {
      _handleError(e, context: 'fetchAgenById');
    }
    throw Exception('Gagal fetch agen $id');
  }

  static Future<Map<String, dynamic>?> fetchDefaultAgen({String? kode}) async {
    try {
      await _setAuthHeader(); // pastikan token login terset
      final res = await _dio.get(
        '/agen/default/',
        queryParameters: kode != null ? {'kode': kode} : null,
      );
      if (res.statusCode == 200 && res.data != null) 
        return Map<String, dynamic>.from(res.data);
    } catch (e) {
      _handleError(e, context: 'fetchDefaultAgen');
    }
    return null;
  }
    
  // ====================================
  // 👥 JAMAAH
  // ====================================
  static Future<List<Map<String, dynamic>>> fetchJamaah({Map<String, dynamic>? queryParams}) async {
    try {
      final res = await get('/jamaah/', query: queryParams);
      final data = res.data;
      if (res.statusCode == 200) {
        if (data is Map && data.containsKey('results')) return List<Map<String, dynamic>>.from(data['results']);
        if (data is List) return List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      _handleError(e, context: 'fetchJamaah');
    }
    return [];
  }

  static Future<bool> deleteJamaah(int id) async {
    await _setAuthHeader();
    try {
      final res = await _dio.delete('/jamaah/$id/');
      return res.statusCode == 204;
    } catch (e) {
      _handleError(e, context: 'deleteJamaah');
      return false;
    }
  }

  // ====================================
  // 📤 SUBMIT PENDAFTARAN JAMAAH
  // ====================================
  static Future<bool> submitPendaftaran(
    Map<String, dynamic> data, {
    File? fotoFile,
    File? fotoKtpFile,
    File? buktiTransferFile,
  }) async {
    try {
      await _setAuthHeader();

      final formData = FormData.fromMap({
        ...data,
        if (fotoFile != null)
          'foto': await MultipartFile.fromFile(fotoFile.path),
        if (fotoKtpFile != null)
          'foto_ktp': await MultipartFile.fromFile(fotoKtpFile.path),
        if (buktiTransferFile != null)
          'bukti_transfer': await MultipartFile.fromFile(buktiTransferFile.path),
      });

      final res = await _dio.post('/jamaah/', data: formData);

      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      _handleError(e, context: 'submitPendaftaran');
      return false;
    }
  }

  // ====================================
  // 💰 PEMBAYARAN
  // ====================================
  static Future<List<Map<String, dynamic>>> fetchPembayaran() async {
    try {
      final res = await get('/pembayaran/');
      final data = res.data;
      if (res.statusCode == 200) {
        if (data is List) return List<Map<String, dynamic>>.from(data);
        if (data is Map && data.containsKey('results')) return List<Map<String, dynamic>>.from(data['results']);
      }
    } catch (e) {
      _handleError(e, context: 'fetchPembayaran');
    }
    return [];
  }

  static Future<bool> verifikasiPembayaran({required int idPembayaran, required bool disetujui}) async {
    await _setAuthHeader();
    try {
      final res = await _dio.patch('/pembayaran/$idPembayaran/', data: {'status': disetujui ? 'valid' : 'ditolak'});
      return res.statusCode == 200;
    } catch (e) {
      _handleError(e, context: 'verifikasiPembayaran');
      return false;
    }
  }

  // ======================================================
  // 🔄 KOMPATIBILITAS UNTUK SCREEN-LAMA
  // ======================================================
  static Future<List<dynamic>> fetchPaket() async {
    try {
      await _setAuthHeader();
      final res = await _dio.get('/paket-umroh/');
      final data = res.data;
      if (data is List) return data;
      if (data is Map && data.containsKey('results')) return data['results'];
    } catch (e) {
      _handleError(e, context: 'fetchPaket');
    }
    return [];
  }
}
