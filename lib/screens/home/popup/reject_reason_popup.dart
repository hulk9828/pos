import 'package:flutter/material.dart';

class RejectReasonPopup extends StatefulWidget {
  @override
  _RejectReasonPopupState createState() => _RejectReasonPopupState();
}

class _RejectReasonPopupState extends State<RejectReasonPopup> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Reject Reason"),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Enter reason for rejection",
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              value == null || value.trim().isEmpty ? "Reason is required" : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, _reasonController.text.trim());
            }
          },
          child: const Text("Submit"),
        ),
      ],
    );
  }
}
