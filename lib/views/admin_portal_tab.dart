import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/api_service.dart';
import '../viewmodels/admin_viewmodel.dart';

class AdminPortalTab extends StatefulWidget {
  const AdminPortalTab({super.key});

  @override
  State<AdminPortalTab> createState() => _AdminPortalTabState();
}

class _AdminPortalTabState extends State<AdminPortalTab> {
  final _vm = AdminViewModel();
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController(text: 'Admin123');
  final _itemNameCtrl = TextEditingController();
  final _itemDescCtrl = TextEditingController();
  final _newAdminUserCtrl = TextEditingController();
  final _newAdminPassCtrl = TextEditingController();

  @override
  void dispose() {
    _vm.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    _itemNameCtrl.dispose();
    _itemDescCtrl.dispose();
    _newAdminUserCtrl.dispose();
    _newAdminPassCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteClaim(Map<String, dynamic> claim) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Claim'),
        content: const Text(
          'Are you sure you want to permanently delete this claim?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final msg = await _vm.deleteClaim(claim);
    _showMsg(msg);
  }

  void _openEditItemDialog(Map<String, dynamic> item) {
    final editNameCtrl = TextEditingController(
      text: (item['itemName'] ?? item['ItemName'] ?? '').toString(),
    );
    final editDescCtrl = TextEditingController(
      text: (item['description'] ?? item['Description'] ?? '').toString(),
    );
    File? replacementPhoto;
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Posted Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: editNameCtrl,
                  decoration: const InputDecoration(labelText: 'Item Name'),
                ),
                TextField(
                  controller: editDescCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await ImagePicker()
                        .pickImage(source: ImageSource.gallery);
                    if (picked != null && ctx.mounted) {
                      setDialogState(() => replacementPhoto = File(picked.path));
                    }
                  },
                  icon: const Icon(Icons.image),
                  label: Text(
                    replacementPhoto == null
                        ? 'Select Cartoon / Photo'
                        : 'New Photo Selected',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final navigator = Navigator.of(ctx);
                      setDialogState(() => saving = true);
                      final msg = await _vm.updateFoundItem(
                        item: item,
                        itemName: editNameCtrl.text,
                        description: editDescCtrl.text,
                        replacementPhoto: replacementPhoto,
                      );
                      if (!ctx.mounted) return;
                      navigator.pop();
                      _showMsg(msg);
                    },
              child: Text(saving ? 'Saving...' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        if (!_vm.isLoggedIn) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Admin Login',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: _userCtrl,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final msg = await _vm.login(_userCtrl.text, _passCtrl.text);
                  _showMsg(msg);
                },
                child: const Text('Login'),
              ),
            ],
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Post Found Item',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _vm.logout,
                  child: const Text('Logout'),
                ),
              ],
            ),
            TextField(
              controller: _itemNameCtrl,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            TextField(
              controller: _itemDescCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _vm.pickFoundImage,
              icon: const Icon(Icons.image),
              label: Text(
                _vm.foundImage == null ? 'Select Image' : 'Image Selected',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                final msg = await _vm.postFoundItem(
                  _itemNameCtrl.text,
                  _itemDescCtrl.text,
                );
                if (msg == 'Found item posted!') {
                  _itemNameCtrl.clear();
                  _itemDescCtrl.clear();
                }
                _showMsg(msg);
              },
              child: const Text('Publish Found Item'),
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Items & Claim Requests',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () async {
                    final err = await _vm.fetchPostedItemsAndClaims();
                    if (err != null) _showMsg(err);
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh items & claims',
                ),
              ],
            ),
            if (_vm.loadingItems)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_vm.postedItems.isEmpty)
              const Text('No posted items loaded.')
            else
              ..._vm.postedItems.map((raw) {
                final item = raw as Map<String, dynamic>;
                final imgUrl = ApiService.resolveUrl(
                  (item['animeImageUrl'] ?? '').toString(),
                );
                final itemClaims = _vm.claimsForItem(item);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        imgUrl,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image_not_supported),
                      ),
                    ),
                    title: Text(
                      (item['itemName'] ?? item['ItemName'] ?? '').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${itemClaims.length} claim(s) • ${(item['description'] ?? item['Description'] ?? '').toString()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit item',
                          onPressed: () => _openEditItemDialog(item),
                        ),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                    children: [
                      if (itemClaims.isEmpty)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'No claim requests submitted for this item yet.',
                            ),
                          ),
                        )
                      else
                        ...itemClaims.map((claim) {
                          final claimantName = (claim['fullName'] ??
                                  claim['FullName'] ??
                                  'Unknown')
                              .toString();
                          final mobile = (claim['mobileNumber'] ??
                                  claim['MobileNumber'] ??
                                  '')
                              .toString();
                          final faculty =
                              (claim['faculty'] ?? claim['Faculty'] ?? '')
                                  .toString();
                          final year = (claim['yearOfStudy'] ??
                                  claim['YearOfStudy'] ??
                                  '')
                              .toString();
                          final proof = (claim['itemDescription'] ??
                                  claim['ItemDescription'] ??
                                  claim['proof'] ??
                                  '')
                              .toString();
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Claimant: $claimantName',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (mobile.isNotEmpty)
                                        Text('Mobile: $mobile'),
                                      if (faculty.isNotEmpty || year.isNotEmpty)
                                        Text(
                                          'Faculty: $faculty${year.isNotEmpty ? ' • Year: $year' : ''}',
                                        ),
                                      if (proof.isNotEmpty) Text('Proof: $proof'),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  tooltip: 'Delete claim',
                                  onPressed: () => _deleteClaim(claim),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                );
              }),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lost Item Reports',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () async {
                    final err = await _vm.fetchPostedItemsAndClaims();
                    if (err != null) _showMsg(err);
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh lost reports',
                ),
              ],
            ),
            if (_vm.loadingItems)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_vm.lostReports.isEmpty)
              const Text('No lost item reports loaded.')
            else
              ..._vm.lostReports.map((raw) {
                final report = raw as Map<String, dynamic>;
                final name =
                    (report['fullName'] ?? report['FullName'] ?? 'Unknown')
                        .toString();
                final itemName = (report['lostItemName'] ??
                        report['LostItemName'] ??
                        '')
                    .toString();
                final mobile =
                    (report['mobileNumber'] ?? report['MobileNumber'] ?? '')
                        .toString();
                final desc =
                    (report['description'] ?? report['Description'] ?? '')
                        .toString();
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      itemName.isNotEmpty ? '$itemName ($name)' : name,
                    ),
                    subtitle: Text(
                      [mobile, desc].where((s) => s.isNotEmpty).join(' • '),
                    ),
                  ),
                );
              }),
            const Divider(height: 32),
            const Text(
              'Add Admin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: _newAdminUserCtrl,
              decoration:
                  const InputDecoration(labelText: 'New Admin Username'),
            ),
            TextField(
              controller: _newAdminPassCtrl,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'New Admin Password'),
            ),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () async {
                final msg = await _vm.addAdmin(
                  _newAdminUserCtrl.text,
                  _newAdminPassCtrl.text,
                );
                _showMsg(msg);
              },
              child: const Text('Create Admin'),
            ),
          ],
        );
      },
    );
  }
}
