import 'package:flutter_riverpod/legacy.dart';
import '../../data/approval_repository.dart';

class ApprovalState {
  final bool isLoading;
  final String? error;
  final List<dynamic> requests;
  final Map<String, dynamic>? currentRequest;

  const ApprovalState({
    this.isLoading = false,
    this.error,
    this.requests = const [],
    this.currentRequest,
  });

  ApprovalState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<dynamic>? requests,
    Map<String, dynamic>? currentRequest,
  }) {
    return ApprovalState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      requests: requests ?? this.requests,
      currentRequest: currentRequest ?? this.currentRequest,
    );
  }
}

class ApprovalNotifier extends StateNotifier<ApprovalState> {
  final ApprovalRepository repository;

  ApprovalNotifier(this.repository) : super(const ApprovalState());

  Future<void> loadHodRequests() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final requests = await repository.hodRequests();
      state = state.copyWith(isLoading: false, requests: requests);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadDafRequests() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final requests = await repository.dafRequests();
      state = state.copyWith(isLoading: false, requests: requests);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadDetails(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final request = await repository.details(id);
      state = state.copyWith(isLoading: false, currentRequest: request);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> performAction({
  required int id,
  required String type,
  required String role,
  String? comment,
}) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final response = await repository.action(
        id: id,
        type: type,
        comment: comment,
      );

      final updated = response.containsKey('data')
          ? Map<String, dynamic>.from(response['data'] as Map)
          : response;

      state = state.copyWith(isLoading: false, currentRequest: updated);

      // Reload the requests list to update stats
      if (role == 'hod') {
  await loadHodRequests();
} else {
  await loadDafRequests();
}

      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final approvalProvider = StateNotifierProvider<ApprovalNotifier, ApprovalState>(
  (ref) {
    return ApprovalNotifier(ref.read(approvalRepositoryProvider));
  },
);
