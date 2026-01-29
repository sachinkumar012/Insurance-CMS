import 'package:flutter/material.dart';

enum ClaimStatus {
  draft,
  submitted,
  approved,
  rejected,
  partiallySettled,
  settled;

  String get label {
    switch (this) {
      case ClaimStatus.draft:
        return 'Draft';
      case ClaimStatus.submitted:
        return 'Submitted';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
      case ClaimStatus.partiallySettled:
        return 'Partially Settled';
      case ClaimStatus.settled:
        return 'Settled';
    }
  }

  Color get color {
    switch (this) {
      case ClaimStatus.draft:
        return Colors.grey;
      case ClaimStatus.submitted:
        return Colors.blue;
      case ClaimStatus.approved:
        return Colors.teal;
      case ClaimStatus.rejected:
        return Colors.red;
      case ClaimStatus.partiallySettled:
        return Colors.orange;
      case ClaimStatus.settled:
        return Colors.green;
    }
  }

  IconData get icon {
    switch (this) {
      case ClaimStatus.draft:
        return Icons.edit_document;
      case ClaimStatus.submitted:
        return Icons.send;
      case ClaimStatus.approved:
        return Icons.check_circle;
      case ClaimStatus.rejected:
        return Icons.cancel;
      case ClaimStatus.partiallySettled:
        return Icons.timelapse;
      case ClaimStatus.settled:
        return Icons.verified;
    }
  }
}
