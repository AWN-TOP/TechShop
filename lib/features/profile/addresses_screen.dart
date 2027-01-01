import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import 'address_store.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  List<SavedAddress> _addresses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await AddressStore.load();
    if (!mounted) return;
    setState(() {
      _addresses = list;
      _loading = false;
    });
  }

  Future<void> _save(List<SavedAddress> list) async {
    setState(() => _addresses = list);
    await AddressStore.save(list);
  }

  Future<void> _openForm({int? index}) async {
    final existing = index == null ? null : _addresses[index];
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final lineCtrl = TextEditingController(text: existing?.line ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
            tr(context, existing == null ? 'add_address' : 'edit_address')),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: labelCtrl,
                  decoration: InputDecoration(
                      labelText: tr(ctx, 'address_label')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration:
                      InputDecoration(labelText: tr(ctx, 'full_name')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: tr(ctx, 'phone')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: lineCtrl,
                  decoration: InputDecoration(labelText: tr(ctx, 'address')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cityCtrl,
                  decoration: InputDecoration(labelText: tr(ctx, 'city')),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (lineCtrl.text.trim().isEmpty && phoneCtrl.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(tr(ctx, 'save')),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (saved == true) {
      final address = SavedAddress(
        label: labelCtrl.text.trim().isEmpty
            ? tr(context, 'address')
            : labelCtrl.text.trim(),
        name: nameCtrl.text.trim(),
        phone: phoneCtrl.text.trim(),
        line: lineCtrl.text.trim(),
        city: cityCtrl.text.trim(),
      );
      final list = List<SavedAddress>.from(_addresses);
      if (index == null) {
        list.insert(0, address);
      } else {
        list[index] = address;
      }
      await _save(list);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'address_saved'))),
        );
      }
    }
    labelCtrl.dispose();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    lineCtrl.dispose();
    cityCtrl.dispose();
  }

  Future<void> _delete(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'delete_address_title')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(ctx, 'delete_confirm')),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final list = List<SavedAddress>.from(_addresses)..removeAt(index);
    await _save(list);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'address_deleted'))),
      );
    }
  }

  Future<void> _setDefault(int index) async {
    if (index == 0) return;
    final list = List<SavedAddress>.from(_addresses);
    final item = list.removeAt(index);
    list.insert(0, item);
    await _save(list);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'addresses')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: Text(tr(context, 'add_address')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _addresses.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      tr(context, 'no_addresses'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: _addresses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final a = _addresses[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined,
                                    color: palette.muted, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    a.label,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (i == 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: primaryColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      tr(context, 'default_address'),
                                      style: const TextStyle(
                                          color: primaryColor,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              [
                                if (a.name.isNotEmpty) a.name,
                                if (a.line.isNotEmpty) a.line,
                                if (a.city.isNotEmpty) a.city,
                                if (a.phone.isNotEmpty) a.phone,
                              ].join(' • '),
                              style: TextStyle(
                                  color: palette.muted, fontSize: 12.5),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (i != 0)
                                  TextButton(
                                    onPressed: () => _setDefault(i),
                                    child:
                                        Text(tr(context, 'set_default')),
                                  ),
                                TextButton(
                                  onPressed: () => _openForm(index: i),
                                  child: Text(tr(context, 'edit')),
                                ),
                                TextButton(
                                  onPressed: () => _delete(i),
                                  style: TextButton.styleFrom(
                                      foregroundColor: errorColor),
                                  child: Text(tr(context, 'delete')),
                                ),
                              ],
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
