class RequisitionHelpers {
  static String statusLabel(String? status) {
    switch (status) {
      case 'pending_hod':
        return 'Pending HOD';
      case 'returned_for_modification':
        return 'Returned for Modification';
      case 'pending_daf':
        return 'Pending DAF';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status ?? '-';
    }
  }

  static String actionLabel(String? action) {
    switch (action) {
      case 'created':
        return 'Created';
      case 'submitted':
        return 'Submitted';
      case 'resubmitted':
        return 'Resubmitted';
      case 'approved_by_hod':
        return 'Approved by HOD';
      case 'rejected_by_hod':
        return 'Rejected by HOD';
      case 'returned_by_hod':
        return 'Returned by HOD';
      case 'approved_by_daf':
        return 'Approved by DAF';
      case 'rejected_by_daf':
        return 'Rejected by DAF';
      case 'returned_by_daf':
        return 'Returned by DAF';
      default:
        return action ?? '-';
    }
  }
}