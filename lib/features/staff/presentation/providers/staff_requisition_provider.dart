import 'package:flutter_riverpod/legacy.dart';
import '../../data/staff_requisition_repository.dart';

class StaffRequisitionState {
  final bool isLoading;
  final String? error;
  final List<dynamic> myRequests;
  final Map<String, dynamic>? currentRequisition;

  const StaffRequisitionState({
    this.isLoading = false,
    this.error,
    this.myRequests = const [],
    this.currentRequisition,
  });

  StaffRequisitionState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<dynamic>? myRequests,
    Map<String, dynamic>? currentRequisition,
  }) {
    return StaffRequisitionState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      myRequests: myRequests ?? this.myRequests,
      currentRequisition: currentRequisition ?? this.currentRequisition,
    );
  }
}

class StaffRequisitionNotifier extends StateNotifier<StaffRequisitionState> {
  final StaffRequisitionRepository repository;

  StaffRequisitionNotifier(this.repository)
    : super(const StaffRequisitionState());

  Future<void> loadMyRequests() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final response = await repository.myRequests();
      final data = (response['data'] as List?) ?? [];
      state = state.copyWith(isLoading: false, myRequests: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<int?> createRequisition({
    required String requisitionDate,
    required String payTo,
    required String costCenterProject,
    required List<Map<String, dynamic>> items,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final response = await repository.createRequisition(
        requisitionDate: requisitionDate,
        payTo: payTo,
        costCenterProject: costCenterProject,
        items: items,
      );

      final data = response.containsKey('data')
          ? Map<String, dynamic>.from(response['data'] as Map)
          : Map<String, dynamic>.from(response);

      state = state.copyWith(isLoading: false, currentRequisition: data);

      return data['id'] as int;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<bool> updateReturned({
    required int id,
    required List<Map<String, dynamic>> items,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await repository.updateReturnedRequisition(id: id, items: items);

      await loadDetails(id);

      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> loadDetails(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final response = await repository.requisitionDetails(id);
      state = state.copyWith(isLoading: false, currentRequisition: response);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> submit(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final response = await repository.submitRequisition(id);

      final data = response.containsKey('data')
          ? Map<String, dynamic>.from(response['data'] as Map)
          : Map<String, dynamic>.from(response);

      state = state.copyWith(isLoading: false, currentRequisition: data);

      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final staffRequisitionProvider =
    StateNotifierProvider<StaffRequisitionNotifier, StaffRequisitionState>((
      ref,
    ) {
      return StaffRequisitionNotifier(
        ref.read(staffRequisitionRepositoryProvider),
      );
    });
