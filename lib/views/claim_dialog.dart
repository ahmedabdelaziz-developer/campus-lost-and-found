import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/claim_request.dart';
import '../models/found_item.dart';
import '../models/validators.dart';
import '../viewmodels/found_items_viewmodel.dart';

Future<void> showClaimDialog({
  required BuildContext context,
  required FoundItem item,
  required FoundItemsViewModel viewModel,
}) async {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final mobileCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final facultyCtrl = TextEditingController();
  final yearCtrl = TextEditingController();
  bool submitting = false;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text('Claim: ${item.raw['itemName'] ?? ''}'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                  textInputAction: TextInputAction.next,
                  validator: Validators.nameOnlyLetters,
                ),
                TextFormField(
                  controller: mobileCtrl,
                  decoration: const InputDecoration(labelText: 'Mobile Number *'),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: Validators.mobileMin11Digits,
                ),
                TextFormField(
                  controller: facultyCtrl,
                  decoration: const InputDecoration(labelText: 'Faculty *'),
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.requiredField(v, 'Faculty'),
                ),
                TextFormField(
                  controller: yearCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Year of Study *'),
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.requiredField(v, 'Year of Study'),
                ),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Proof / Item Details *',
                  ),
                  maxLines: 2,
                  validator: (v) =>
                      Validators.requiredField(v, 'Proof / Item Details'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: submitting ? null : () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: submitting
                ? null
                : () async {
                    if (!formKey.currentState!.validate()) return;
                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(ctx);
                    setDialogState(() => submitting = true);

                    final message = await viewModel.submitClaim(
                      ClaimRequest(
                        itemId: item.raw['itemId'] ?? item.raw['id'],
                        fullName: nameCtrl.text.trim(),
                        mobileNumber: mobileCtrl.text.trim(),
                        faculty: facultyCtrl.text.trim(),
                        yearOfStudy: yearCtrl.text.trim(),
                        itemDescription: descCtrl.text.trim(),
                      ),
                    );

                    if (!ctx.mounted) return;
                    navigator.pop();
                    if (context.mounted) {
                      messenger.showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
            child: Text(submitting ? 'Submitting...' : 'Submit'),
          ),
        ],
      ),
    ),
  );
}
