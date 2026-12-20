import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

const String baseUrl = 'http://10.1.1.160:5240';
const String appTitle = 'HWU Lost & found';

void main() {
  runApp(const CampusLostFoundApp());
}

class CampusLostFoundApp extends StatelessWidget {
  const CampusLostFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0A2463),
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    FoundItemsTab(),
    ReportLostTab(),
    AdminPortalTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                appTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Found'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Report Lost'),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }
}

class FoundItemsTab extends StatefulWidget {
  const FoundItemsTab({super.key});

  @override
  State<FoundItemsTab> createState() => _FoundItemsTabState();
}

class _FoundItemsTabState extends State<FoundItemsTab> {
  List<dynamic> _items = [];
  bool _loading = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadFoundItems();
  }

  Future<void> _loadFoundItems() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/public/found-items'));
      if (res.statusCode == 200) {
        setState(() {
          _items = jsonDecode(res.body) as List<dynamic>;
        });
      } else {
        setState(() {
          _errorText = 'Server returned ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _errorText = 'Connection failed: $e';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openDetailSheet(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FoundItemDetailSheet(
        item: item,
        onClaimPressed: () {
          Navigator.pop(context);
          _openClaimDialog(item);
        },
      ),
    );
  }

  void _openClaimDialog(Map<String, dynamic> item) {
    final nameCtrl = TextEditingController();
    final mobileCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final facultyCtrl = TextEditingController();
    final yearCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Claim: ${item['itemName']}"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
              TextField(controller: mobileCtrl, decoration: const InputDecoration(labelText: 'Mobile Number')),
              TextField(controller: facultyCtrl, decoration: const InputDecoration(labelText: 'Faculty')),
              TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Year of Study')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Proof / Item Details')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final res = await http.post(
                Uri.parse('$baseUrl/api/public/claim-item'),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'itemId': item['itemId'] ?? item['id'],
                  'fullName': nameCtrl.text.trim(),
                  'mobileNumber': mobileCtrl.text.trim(),
                  'faculty': facultyCtrl.text.trim(),
                  'yearOfStudy': yearCtrl.text.trim(),
                  'itemDescription': descCtrl.text.trim(),
                }),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(res.statusCode == 200 ? 'Claim submitted!' : 'Failed: ${res.body}')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_errorText != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorText!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loadFoundItems,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No found items posted yet.'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadFoundItems,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFoundItems,
      child: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.78,
        ),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index] as Map<String, dynamic>;
          final imageUrl = '$baseUrl${item['animeImageUrl'] ?? ''}';
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openDetailSheet(item),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 48),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['itemName'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonal(
                            onPressed: () => _openClaimDialog(item),
                            child: const Text("It's Mine"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ReportLostTab extends StatefulWidget {
  const ReportLostTab({super.key});

  @override
  State<ReportLostTab> createState() => _ReportLostTabState();
}

class _ReportLostTabState extends State<ReportLostTab> {
  final _nameCtrl = TextEditingController();
  final _facultyCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _itemCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  File? _photo;
  bool _submitting = false;

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _photo = File(picked.path));
  }

  Future<void> _submitReport() async {
    setState(() => _submitting = true);
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/public/report-lost'))
        ..fields['fullName'] = _nameCtrl.text.trim()
        ..fields['faculty'] = _facultyCtrl.text.trim()
        ..fields['yearOfStudy'] = _yearCtrl.text.trim()
        ..fields['lostItemName'] = _itemCtrl.text.trim()
        ..fields['description'] = _descCtrl.text.trim()
        ..fields['mobileNumber'] = _mobileCtrl.text.trim();

      if (_photo != null) {
        request.files.add(await http.MultipartFile.fromPath('oldPhoto', _photo!.path));
      }

      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(streamed.statusCode == 200 ? 'Report submitted!' : 'Error: $body')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
        TextField(controller: _facultyCtrl, decoration: const InputDecoration(labelText: 'Faculty')),
        TextField(controller: _yearCtrl, decoration: const InputDecoration(labelText: 'Year of Study')),
        TextField(controller: _itemCtrl, decoration: const InputDecoration(labelText: 'Lost Item Name')),
        TextField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description')),
        TextField(controller: _mobileCtrl, decoration: const InputDecoration(labelText: 'Mobile Number')),
        const SizedBox(height: 12),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _pickPhoto,
              icon: const Icon(Icons.photo),
              label: Text(_photo == null ? 'Attach Old Photo' : 'Photo Selected'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _submitting ? null : _submitReport,
          child: Text(_submitting ? 'Submitting...' : 'Report Lost Item'),
        ),
      ],
    );
  }
}

class AdminPortalTab extends StatefulWidget {
  const AdminPortalTab({super.key});

  @override
  State<AdminPortalTab> createState() => _AdminPortalTabState();
}

class _AdminPortalTabState extends State<AdminPortalTab> {
  static const String _editFoundItemUrl = '$baseUrl/api/admin/update-found-item';
  static const String _adminClaimsUrl = '$baseUrl/api/admin/claims';
  static const String _adminLostReportsUrl = '$baseUrl/api/admin/lost-reports';

  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController(text: 'Admin123');
  final _itemNameCtrl = TextEditingController();
  final _itemDescCtrl = TextEditingController();
  final _newAdminUserCtrl = TextEditingController();
  final _newAdminPassCtrl = TextEditingController();

  String? _jwt;
  File? _foundImage;
  List<dynamic> _postedItems = [];
  List<dynamic> _allClaims = [];
  List<dynamic> _lostReports = [];
  bool _loadingItems = false;

  void _showMsg(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _resolveUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return trimmed.startsWith('/') ? '$baseUrl$trimmed' : '$baseUrl/$trimmed';
  }

  void _openFullImageDialog(String imageUrl, {String title = 'Uploaded Photo'}) {
    if (imageUrl.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Could not load full image.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 12,
              right: 48,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _login() async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/admin/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': _userCtrl.text.trim(), 'password': _passCtrl.text}),
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() => _jwt = data['token'] as String);
        _showMsg('Admin logged in!');
        await _fetchPostedItemsAndClaims();
      } else {
        _showMsg('Login failed (${res.statusCode}): ${res.body}');
      }
    } catch (e) {
      _showMsg('Login error: $e');
    }
  }

  Future<void> _fetchPostedItemsAndClaims() async {
    setState(() => _loadingItems = true);
    try {
      final itemsRes = await http.get(Uri.parse('$baseUrl/api/public/found-items'));
      http.Response? claimsRes;
      http.Response? lostReportsRes;
      if (_jwt != null) {
        claimsRes = await http.get(
          Uri.parse(_adminClaimsUrl),
          headers: {'Authorization': 'Bearer $_jwt'},
        );
        lostReportsRes = await http.get(
          Uri.parse(_adminLostReportsUrl),
          headers: {'Authorization': 'Bearer $_jwt'},
        );
      }

      if (!mounted) return;
      setState(() {
        if (itemsRes.statusCode == 200) {
          _postedItems = jsonDecode(itemsRes.body) as List<dynamic>;
        }
        if (claimsRes != null && claimsRes.statusCode == 200) {
          final decoded = jsonDecode(claimsRes.body);
          if (decoded is List) {
            _allClaims = decoded;
          } else if (decoded is Map) {
            final listVal = decoded['claims'] ?? decoded['data'] ?? decoded['items'];
            if (listVal is List) _allClaims = listVal;
          }
        }
        if (lostReportsRes != null && lostReportsRes.statusCode == 200) {
          final decoded = jsonDecode(lostReportsRes.body);
          if (decoded is List) {
            _lostReports = decoded;
          } else if (decoded is Map) {
            final listVal = decoded['reports'] ?? decoded['lostReports'] ?? decoded['data'] ?? decoded['items'];
            if (listVal is List) _lostReports = listVal;
          }
        }
      });

      if (itemsRes.statusCode != 200) {
        _showMsg('Items load failed (${itemsRes.statusCode}): ${itemsRes.body}');
      } else if (claimsRes != null && claimsRes.statusCode != 200) {
        _showMsg('Claims load (${claimsRes.statusCode}): ${claimsRes.body}');
      } else if (lostReportsRes != null && lostReportsRes.statusCode != 200) {
        _showMsg('Lost reports load (${lostReportsRes.statusCode}): ${lostReportsRes.body}');
      }
    } catch (e) {
      _showMsg('Refresh error: $e');
    } finally {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  List<dynamic> _claimsForItem(Map<String, dynamic> item) {
    final targetId = (item['itemId'] ?? item['ItemId'] ?? item['id'] ?? item['Id'] ?? '').toString();
    final matched = <dynamic>[];

    final nested = item['claims'] ?? item['claimRequests'] ?? item['Claims'];
    if (nested is List) {
      for (final c in nested) {
        if (c is Map<String, dynamic>) matched.add(c);
      }
    }

    if (targetId.isNotEmpty) {
      for (final raw in _allClaims) {
        if (raw is Map<String, dynamic>) {
          final claimItemId = (raw['itemId'] ??
                  raw['ItemId'] ??
                  raw['foundItemId'] ??
                  raw['FoundItemId'] ??
                  '')
              .toString();
          if (claimItemId == targetId) {
            matched.add(raw);
          }
        }
      }
    }
    return matched;
  }

  Future<void> _pickFoundImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _foundImage = File(picked.path));
  }

  Future<void> _postFoundItem() async {
    if (_jwt == null || _foundImage == null) {
      _showMsg('Please log in and select an image first.');
      return;
    }
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/admin/post-found-item'))
        ..headers['Authorization'] = 'Bearer $_jwt'
        ..fields['itemName'] = _itemNameCtrl.text.trim()
        ..fields['description'] = _itemDescCtrl.text.trim()
        ..fields['dateFound'] = DateTime.now().toIso8601String()
        ..files.add(await http.MultipartFile.fromPath('animeImage', _foundImage!.path));

      final streamed = await req.send();
      final body = await streamed.stream.bytesToString();
      if (!mounted) return;
      _showMsg(
        streamed.statusCode == 200 || streamed.statusCode == 201
            ? 'Found item posted!'
            : 'Post failed (${streamed.statusCode}): $body',
      );
      if (streamed.statusCode == 200 || streamed.statusCode == 201) {
        _itemNameCtrl.clear();
        _itemDescCtrl.clear();
        setState(() => _foundImage = null);
        await _fetchPostedItemsAndClaims();
      }
    } catch (e) {
      _showMsg('Post error: $e');
    }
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
                    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      setDialogState(() => replacementPhoto = File(picked.path));
                    }
                  },
                  icon: const Icon(Icons.image),
                  label: Text(
                    replacementPhoto == null ? 'Select Cartoon / Photo' : 'New Photo Selected',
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
                      if (_jwt == null) return;
                      setDialogState(() => saving = true);
                      try {
                        final itemId = (item['itemId'] ?? item['ItemId'] ?? item['id'] ?? item['Id'] ?? '').toString();
                        final req = http.MultipartRequest('POST', Uri.parse(_editFoundItemUrl))
                          ..headers['Authorization'] = 'Bearer $_jwt'
                          ..fields['itemId'] = itemId
                          ..fields['id'] = itemId
                          ..fields['itemName'] = editNameCtrl.text.trim()
                          ..fields['description'] = editDescCtrl.text.trim();

                        if (replacementPhoto != null) {
                          req.files.add(
                            await http.MultipartFile.fromPath('animeImage', replacementPhoto!.path),
                          );
                        }

                        final streamed = await req.send();
                        final body = await streamed.stream.bytesToString();
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);

                        final ok = streamed.statusCode == 200 || streamed.statusCode == 204;
                        _showMsg(
                          ok
                              ? 'Item updated successfully!'
                              : 'Update failed (${streamed.statusCode}): $body',
                        );
                        if (ok) {
                          await _fetchPostedItemsAndClaims();
                        }
                      } catch (e) {
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        _showMsg('Update exception: $e');
                      } finally {
                        if (ctx.mounted) setDialogState(() => saving = false);
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addAdmin() async {
    if (_jwt == null) return;
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/admin/add-admin'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_jwt',
        },
        body: jsonEncode({
          'username': _newAdminUserCtrl.text.trim(),
          'password': _newAdminPassCtrl.text,
        }),
      );
      if (!mounted) return;
      _showMsg(res.statusCode == 200 ? 'Admin added!' : 'Error (${res.statusCode}): ${res.body}');
    } catch (e) {
      _showMsg('Add admin error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_jwt == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Admin Login', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          TextField(controller: _userCtrl, decoration: const InputDecoration(labelText: 'Username')),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _login, child: const Text('Login')),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Post Found Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () => setState(() => _jwt = null), child: const Text('Logout')),
          ],
        ),
        TextField(controller: _itemNameCtrl, decoration: const InputDecoration(labelText: 'Item Name')),
        TextField(controller: _itemDescCtrl, decoration: const InputDecoration(labelText: 'Description')),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pickFoundImage,
          icon: const Icon(Icons.image),
          label: Text(_foundImage == null ? 'Select Image' : 'Image Selected'),
        ),
        const SizedBox(height: 8),
        FilledButton(onPressed: _postFoundItem, child: const Text('Publish Found Item')),
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Items & Claim Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
              onPressed: _fetchPostedItemsAndClaims,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh items & claims',
            ),
          ],
        ),
        if (_loadingItems)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_postedItems.isEmpty)
          const Text('No posted items loaded.')
        else
          ..._postedItems.map((raw) {
            final item = raw as Map<String, dynamic>;
            final imgUrl = _resolveUrl((item['animeImageUrl'] ?? '').toString());
            final itemClaims = _claimsForItem(item);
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
                    errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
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
                        child: Text('No claim requests submitted for this item yet.'),
                      ),
                    )
                  else
                    ...itemClaims.map((claim) {
                      final claimantName = (claim['fullName'] ?? claim['FullName'] ?? 'Unknown').toString();
                      final mobile = (claim['mobileNumber'] ?? claim['MobileNumber'] ?? '').toString();
                      final faculty = (claim['faculty'] ?? claim['Faculty'] ?? '').toString();
                      final year = (claim['yearOfStudy'] ?? claim['YearOfStudy'] ?? '').toString();
                      final proof = (claim['itemDescription'] ?? claim['ItemDescription'] ?? claim['proof'] ?? '').toString();
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Claimant: $claimantName', style: const TextStyle(fontWeight: FontWeight.bold)),
                            if (mobile.isNotEmpty) Text('Mobile: $mobile'),
                            if (faculty.isNotEmpty || year.isNotEmpty)
                              Text('Faculty: $faculty${year.isNotEmpty ? ' • Year: $year' : ''}'),
                            if (proof.isNotEmpty) Text('Proof: $proof'),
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
            const Text('Lost Item Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
              onPressed: _fetchPostedItemsAndClaims,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh lost reports',
            ),
          ],
        ),
        if (_loadingItems)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_lostReports.isEmpty)
          const Text('No lost item reports submitted yet.')
        else
          ..._lostReports.map((raw) {
            final report = raw as Map<String, dynamic>;
            final itemName = (report['lostItemName'] ?? report['LostItemName'] ?? 'Lost Item').toString();
            final fullName = (report['fullName'] ?? report['FullName'] ?? 'Unknown').toString();
            final mobile = (report['mobileNumber'] ?? report['MobileNumber'] ?? '').toString();
            final faculty = (report['faculty'] ?? report['Faculty'] ?? '').toString();
            final year = (report['yearOfStudy'] ?? report['YearOfStudy'] ?? '').toString();
            final desc = (report['description'] ?? report['Description'] ?? '').toString();
            final rawPhoto = (report['oldPhotoUrl'] ??
                    report['OldPhotoUrl'] ??
                    report['photoUrl'] ??
                    report['PhotoUrl'] ??
                    '')
                .toString();
            final photoUrl = _resolveUrl(rawPhoto);

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                leading: photoUrl.isNotEmpty
                    ? GestureDetector(
                        onTap: () => _openFullImageDialog(photoUrl, title: itemName),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            photoUrl,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                          ),
                        ),
                      )
                    : const Icon(Icons.search, size: 32),
                title: Text(
                  itemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Reported by $fullName${mobile.isNotEmpty ? ' • $mobile' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (faculty.isNotEmpty || year.isNotEmpty)
                          Text('Faculty: $faculty${year.isNotEmpty ? ' • Year: $year' : ''}'),
                        if (mobile.isNotEmpty) Text('Mobile: $mobile'),
                        if (desc.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text('Description: $desc'),
                        ],
                        if (photoUrl.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () => _openFullImageDialog(photoUrl, title: itemName),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                photoUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Text('Could not load uploaded photo.'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tap image to view full size',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        const Divider(height: 32),
        const Text('Create New Admin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextField(
          controller: _newAdminUserCtrl,
          decoration: const InputDecoration(labelText: 'New Admin Username'),
        ),
        TextField(
          controller: _newAdminPassCtrl,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New Admin Password'),
        ),
        const SizedBox(height: 8),
        FilledButton.tonal(onPressed: _addAdmin, child: const Text('Add Admin')),
      ],
    );
  }
}

class FoundItemDetailSheet extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback? onClaimPressed;

  const FoundItemDetailSheet({
    super.key,
    required this.item,
    this.onClaimPressed,
  });

  String _resolveImageUrl() {
    final raw = (item['animeImageUrl'] ??
            item['imageUrl'] ??
            item['ImageUrl'] ??
            item['imagePath'] ??
            item['ImagePath'] ??
            '')
        .toString()
        .trim();
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    return raw.startsWith('/') ? '$baseUrl$raw' : '$baseUrl/$raw';
  }

  @override
  Widget build(BuildContext context) {
    final name = (item['itemName'] ?? item['ItemName'] ?? 'Found Item').toString();
    final description =
        (item['description'] ?? item['Description'] ?? 'No description provided.').toString();
    final dateFound = (item['dateFound'] ?? item['DateFound'] ?? '').toString();
    final imageUrl = _resolveImageUrl();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image, size: 48),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (dateFound.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(dateFound, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 14),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onClaimPressed != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onClaimPressed,
                  child: const Text("It's Mine"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
