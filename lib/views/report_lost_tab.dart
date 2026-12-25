import 'package:flutter/material.dart';
import '../models/lost_report.dart';
import '../viewmodels/report_lost_viewmodel.dart';

class ReportLostTab extends StatefulWidget {
  const ReportLostTab({super.key});

  @override
  State<ReportLostTab> createState() => _ReportLostTabState();
}

class _ReportLostTabState extends State<ReportLostTab> {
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

  Future<void> _submit() async {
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Full Name'),
          ),
          TextField(
            controller: _facultyCtrl,
            decoration: const InputDecoration(labelText: 'Faculty'),
          ),
          TextField(
            controller: _yearCtrl,
            decoration: const InputDecoration(labelText: 'Year of Study'),
          ),
          TextField(
            controller: _itemCtrl,
            decoration: const InputDecoration(labelText: 'Lost Item Name'),
          ),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          TextField(
            controller: _mobileCtrl,
            decoration: const InputDecoration(labelText: 'Mobile Number'),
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
            child: Text(_vm.submitting ? 'Submitting...' : 'Report Lost Item'),
          ),
        ],
      ),
    );
  }
}
