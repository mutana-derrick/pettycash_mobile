import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';

class StaffRequisitionRepository {
  final Dio dio;

  StaffRequisitionRepository(this.dio);

  Future<Map<String, dynamic>> createRequisition({
    required String requisitionDate,
    required String payTo,
    required String costCenterProject,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await dio.post(
      '/requisitions',
      data: {
        'requisition_date': requisitionDate,
        'pay_to': payTo,
        'cost_center_project': costCenterProject,
        'items': items,
      },
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> myRequests() async {
    final response = await dio.get('/requisitions/my');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> requisitionDetails(int id) async {
    final response = await dio.get('/requisitions/$id');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> submitRequisition(int id) async {
    final response = await dio.post('/requisitions/$id/submit');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> updateReturnedRequisition({
    required int id,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await dio.put(
      '/requisitions/$id',
      data: {
        'items': items,
      },
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}

final staffRequisitionRepositoryProvider = Provider<StaffRequisitionRepository>((ref) {
  return StaffRequisitionRepository(ref.read(dioProvider));
});