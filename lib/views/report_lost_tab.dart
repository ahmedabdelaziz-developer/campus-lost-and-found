import 'package:flutter/material.dart';
import '../models/lost_report.dart';
import '../models/validators.dart';
import '../viewmodels/report_lost_viewmodel.dart';

class ReportLostTab extends StatefulWidget {
  const ReportLostTab({super.key});

  @override
  State<ReportLostTab> createState() => _ReportLostTabState();
}

class _ReportLostTabState extends State<ReportLostTab> {
  final _formKey = GlobalKey<FormState>();
  final _vm = ReportLostViewModel();
  final _nameCtrl = TextEditingController();
  final _facultyCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _itemCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();

  @override
  void dispose() {
    _vm.dispose();
    _nameCtrl.dispose();
    _facultyCtrl.dispose();
    _yearCtrl.dispose();
    _itemCtrl.dispose();
    _descCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  String? _validateMobile(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Mobile Number is required.';
    if (digits.length < 11) {
      return 'Enter a valid mobile number (at least 11 digits).';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Please fix the highlighted fields before submitting.')),
      );
      return;
    }

    final message = await _vm.submitReport(
      LostReport(
        fullName: _nameCtrl.text.trim(),
        faculty: _facultyCtrl.text.trim(),
        yearOfStudy: _yearCtrl.text.trim(),
        lostItemName: _itemCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        mobileNumber: _mobileCtrl.text.trim(),
        oldPhoto: _vm.photo,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) => validateRequired(v, 'Full Name'),
            ),
            TextFormField(
              controller: _facultyCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Faculty'),
              validator: (v) => validateRequired(v, 'Faculty'),
            ),
            TextFormField(
              controller: _yearCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Year of Study'),
              validator: validateYearOfStudy,
            ),
            TextFormField(
              controller: _itemCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Lost Item Name'),
              validator: (v) => validateRequired(v, 'Lost Item Name'),
            ),
            TextFormField(
              controller: _descCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (v) => validateRequired(v, 'Description'),
            ),
            TextFormField(
              controller: _mobileCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Mobile Number'),
              validator: _validateMobile,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _vm.pickPhoto,
                  icon: const Icon(Icons.photo),
                  label: Text(
                    _vm.photo == null ? 'Attach Old Photo' : 'Photo Selected',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _vm.submitting ? null : _submit,
              child:
                  Text(_vm.submitting ? 'Submitting...' : 'Report Lost Item'),
            ),
          ],
        ),
      ),
    );
  }
}
