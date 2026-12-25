import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/found_item.dart';
import '../viewmodels/found_items_viewmodel.dart';
import 'claim_dialog.dart';
import 'found_item_detail_sheet.dart';

class FoundItemsTab extends StatefulWidget {
  const FoundItemsTab({super.key});

  @override
  State<FoundItemsTab> createState() => _FoundItemsTabState();
}

class _FoundItemsTabState extends State<FoundItemsTab> {
  final _vm = FoundItemsViewModel();

  @override
  void initState() {
    super.initState();
    _vm.loadFoundItems();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _openDetailSheet(FoundItem item) {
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
          showClaimDialog(context: context, item: item, viewModel: _vm);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        if (_vm.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_vm.errorText != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_vm.errorText!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _vm.loadFoundItems,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        if (_vm.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No found items posted yet.'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _vm.loadFoundItems,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _vm.loadFoundItems,
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.78,
            ),
            itemCount: _vm.items.length,
            itemBuilder: (context, index) {
              final item = _vm.items[index];
              final imageUrl = ApiService.resolveUrl(item.animeImageUrl);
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
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.image_not_supported,
                            size: 48,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (item.raw['itemName'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.tonal(
                                onPressed: () => showClaimDialog(
                                  context: context,
                                  item: item,
                                  viewModel: _vm,
                                ),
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
      },
    );
  }
}
