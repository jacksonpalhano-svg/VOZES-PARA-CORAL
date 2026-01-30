// API Service para Backend de Processamento de Áudio
// Criador: Jackson Palhano Santos Gomes
//
// BACKEND URL: Configure no arquivo .env ou diretamente aqui
// Exemplo: https://vocal-separator-api.railway.app

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../models/audio_file_model.dart';

class ApiService {
  // TODO: Substituir pela URL do seu backend em produção
  static const String BASE_URL = 'http://localhost:8000';
  
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BASE_URL,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 10), // Processamento pode demorar
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Configurar token de autenticação
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Upload e processar áudio
  Future<AudioFileModel> processAudio({
    required File audioFile,
    required String userId,
    required int quality,
    String? customFileName,
  }) async {
    try {
      // Preparar FormData para upload
      final formData = FormData.fromMap({
        'audio_file': await MultipartFile.fromFile(
          audioFile.path,
          filename: customFileName ?? audioFile.path.split('/').last,
          contentType: MediaType('audio', 'mpeg'),
        ),
        'user_id': userId,
        'quality': quality,
        'custom_file_name': customFileName,
      });

      // Fazer upload
      final response = await _dio.post(
        '/api/v1/audio/process',
        data: formData,
        onSendProgress: (sent, total) {
          print('Upload: ${(sent / total * 100).toStringAsFixed(0)}%');
        },
      );

      return AudioFileModel.fromJson(response.data);
    } on DioException catch (e) {
      print('Erro na requisição: ${e.message}');
      if (e.response != null) {
        print('Status: ${e.response?.statusCode}');
        print('Data: ${e.response?.data}');
      }
      rethrow;
    }
  }

  // Verificar status do processamento
  Future<AudioFileModel> checkProcessingStatus(String audioId) async {
    try {
      final response = await _dio.get('/api/v1/audio/$audioId/status');
      return AudioFileModel.fromJson(response.data);
    } on DioException catch (e) {
      print('Erro ao verificar status: ${e.message}');
      rethrow;
    }
  }

  // Baixar arquivo processado
  Future<String> downloadTrack({
    required String downloadUrl,
    required String savePath,
    Function(int, int)? onProgress,
  }) async {
    try {
      await _dio.download(
        downloadUrl,
        savePath,
        onReceiveProgress: onProgress,
      );
      return savePath;
    } on DioException catch (e) {
      print('Erro no download: ${e.message}');
      rethrow;
    }
  }

  // Listar arquivos do usuário
  Future<List<AudioFileModel>> getUserAudioFiles(String userId) async {
    try {
      final response = await _dio.get('/api/v1/audio/user/$userId');
      final List<dynamic> data = response.data['files'];
      return data.map((json) => AudioFileModel.fromJson(json)).toList();
    } on DioException catch (e) {
      print('Erro ao listar arquivos: ${e.message}');
      rethrow;
    }
  }

  // Deletar arquivo
  Future<void> deleteAudioFile(String audioId) async {
    try {
      await _dio.delete('/api/v1/audio/$audioId');
    } on DioException catch (e) {
      print('Erro ao deletar arquivo: ${e.message}');
      rethrow;
    }
  }

  // Health check
  Future<bool> checkServerHealth() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
