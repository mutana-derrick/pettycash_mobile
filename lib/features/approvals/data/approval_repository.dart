import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';

class ApprovalRepository {
  final Dio dio;

  ApprovalRepository(this.dio);

  Future<List<dynamic>> hodRequests() async {
    final response = await dio.get('/hod/requisitions');
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> dafRequests() async {
    final response = await dio.get('/daf/requisitions');
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> details(int id) async {
    final response = await dio.get('/requisitions/$id');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> action({
    required int id,
    required String type,
    String? comment,
  }) async {
    final response = await dio.post(
      '/requisitions/$id/action',
      data: {
        'type': type,
        'comment': comment,
      },
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}

final approvalRepositoryProvider = Provider<ApprovalRepository>((ref) {
  return ApprovalRepository(ref.read(dioProvider));
});