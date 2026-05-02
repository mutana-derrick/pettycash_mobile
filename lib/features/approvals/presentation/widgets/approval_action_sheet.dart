import 'package:flutter/material.dart';

class ApprovalActionSheet extends StatefulWidget {
  final String title;
  final String actionLabel;
  final Future<void> Function(String comment) onSubmit;

  const ApprovalActionSheet({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onSubmit,
  });

  @override
  State<ApprovalActionSheet> createState() => _ApprovalActionSheetState();
}

class _ApprovalActionSheetState extends State<ApprovalActionSheet> {
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Comment',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () async {
                      setState(() => _isSubmitting = true);
                      await widget.onSubmit(_commentController.text.trim());
                      if (mounted) Navigator.pop(context);
                    },
              child: _isSubmitting
                  ? const CircularProgressIndicator()
                  : Text(widget.actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}