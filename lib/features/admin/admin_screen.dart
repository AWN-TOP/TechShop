import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/constants.dart';
import '../../core/app_strings.dart';
import '../../shared/widgets/network_image_with_loader.dart';

import '../catalog/catalog_service.dart';
import '../catalog/category_constants.dart';
import '../catalog/demo_products.dart';
import '../catalog/models/category.dart';
import '../catalog/coupon_service.dart';
import '../catalog/models/product.dart';
import '../catalog/reviews_service.dart';
import '../notifications/notifications_service.dart';
import '../orders/order_model.dart';
import '../orders/order_pdf_service.dart';
import '../orders/orders_service.dart';
import '../profile/returns_service.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go('/catalog'),
          ),
          title: Text(tr(context, 'admin_title')),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: tr(context, 'tab_products')),
              Tab(text: tr(context, 'tab_categories')),
              Tab(text: tr(context, 'tab_orders')),
              Tab(text: tr(context, 'tab_returns')),
              Tab(text: tr(context, 'tab_reviews')),
              Tab(text: tr(context, 'tab_coupons')),
              Tab(text: tr(context, 'tab_notifications')),
              Tab(text: tr(context, 'tab_stats')),
            ],
          ),
        ),
        body: TabBarView(
          children: const [
            _ProductsTab(),
            _CategoriesTab(),
            _OrdersTab(),
            _ReturnsTab(),
            _ReviewsTab(),
            _CouponsTab(),
            _NotificationsTab(),
            _StatsTab(),
          ],
        ),
      ),
    );
  }
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab();

  Future<void> _seedDemoProducts(
    BuildContext context,
    List<ProductCategory> categories,
  ) async {
    final service = CatalogService();
    final byName = <String, String>{
      for (final c in categories) c.name.toLowerCase(): c.id,
    };
    final existing = await service.productsStream().first;
    final existingNames =
        existing.map((p) => p.name.toLowerCase().trim()).toSet();
    var added = 0;
    for (final demo in demoProducts) {
      final categoryId = byName[demo.category.toLowerCase()];
      if (categoryId == null) continue;
      if (existingNames.contains(demo.name.toLowerCase().trim())) continue;
      await service.addProduct(Product(
        id: '',
        name: demo.name,
        description: demo.description,
        price: demo.price,
        categoryId: categoryId,
        imageUrl: demo.imageUrl,
        stock: demo.stock,
        oldPrice: demo.oldPrice,
        badge: demo.badge,
        images: [demo.imageUrl],
        specs: demo.specs,
      ));
      added++;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'demo_products_added').replaceAll('{count}', '$added'))),
      );
    }
  }

  Future<void> _openForm(
    BuildContext context,
    List<ProductCategory> categories, {
    Product? product,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ProductFormDialog(
        categories: categories,
        product: product,
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context,
              product == null ? 'product_added' : 'product_updated')),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context, Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'delete_product_title')),
        content: Text(tr(context, 'delete_product_msg')
            .replaceAll('{name}', product.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'cancel')),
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
    await CatalogService().deleteProduct(product.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'product_deleted'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = CatalogService();
    return StreamBuilder<List<Product>>(
      stream: service.productsStream(),
      builder: (context, productSnap) {
        return StreamBuilder<List<ProductCategory>>(
          stream: service.categoriesStream(),
          builder: (context, categorySnap) {
            final products = productSnap.data ?? [];
            final categories = categorySnap.data ?? [];
            final categoryName = <String, String>{
              for (final c in categories) c.id: c.name,
            };
            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: FloatingActionButton.extended(
                onPressed: categories.isEmpty
                    ? null
                    : () => _openForm(context, categories),
                icon: const Icon(Icons.add),
                label: Text(tr(context, 'tab_products')),
              ),
              body: products.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              categories.isEmpty
                                  ? tr(context, 'no_products_admin_cats')
                                  : tr(context, 'no_products_admin'),
                              textAlign: TextAlign.center,
                            ),
                            if (categories.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _seedDemoProducts(context, categories),
                                icon: const Icon(Icons.auto_awesome),
                                label: Text(
                                    tr(context, 'add_demo_products')),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: categories.isEmpty
                                  ? null
                                  : () => _seedDemoProducts(
                                      context, categories),
                              icon: const Icon(Icons.auto_awesome, size: 17),
                              label: Text(tr(context, 'add_demo_products')),
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 42)),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      itemCount: products.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final p = products[i];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 52,
                                  height: 52,
                                  child: NetworkImageWithLoader(
                                    p.imageUrl,
                                    radius: 10,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${p.price.toStringAsFixed(2)} MAD • ${categoryName[p.categoryId] ?? tr(context, 'nav_shop')} • ${tr(context, 'stock')} ${p.stock}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                      if (p.stock <= 3)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 3),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                  Icons.warning_amber_rounded,
                                                  size: 13,
                                                  color: Color(0xFFF59E0B)),
                                              const SizedBox(width: 4),
                                              Text(
                                                tr(context, 'low_stock'),
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Color(0xFFF59E0B),
                                                    fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: tr(context, 'flash_toggle'),
                                  icon: Icon(
                                    p.badge == 'flash'
                                        ? Icons.bolt
                                        : Icons.bolt_outlined,
                                    color: p.badge == 'flash'
                                        ? const Color(0xFFF59E0B)
                                        : null,
                                  ),
                                  onPressed: () => CatalogService()
                                      .updateProduct(p.badge == 'flash'
                                          ? p.copyWith(clearBadge: true)
                                          : p.copyWith(badge: 'flash')),
                                ),
                                IconButton(
                                  tooltip: tr(context, 'edit'),
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _openForm(context, categories, product: p),
                                ),
                                IconButton(
                                  tooltip: tr(context, 'delete_confirm'),
                                  icon: Icon(Icons.delete_outline,
                                      color: Theme.of(context).colorScheme.error),
                                  onPressed: () => _delete(context, p),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  final List<ProductCategory> categories;
  final Product? product;
  const _ProductFormDialog({required this.categories, this.product});

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _SpecField {
  final TextEditingController keyCtrl;
  final TextEditingController valueCtrl;
  _SpecField(String key, String value)
      : keyCtrl = TextEditingController(text: key),
        valueCtrl = TextEditingController(text: value);
  void dispose() {
    keyCtrl.dispose();
    valueCtrl.dispose();
  }
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _oldPriceCtrl;
  late final TextEditingController _stockCtrl;
  final List<String> _images = [];
  final List<_SpecField> _specs = [];
  String? _categoryId;
  String? _badge;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
        text: p == null ? '' : p.price.toStringAsFixed(2));
    _oldPriceCtrl = TextEditingController(
        text: p?.oldPrice == null ? '' : p!.oldPrice!.toStringAsFixed(0));
    _stockCtrl = TextEditingController(text: p == null ? '' : '${p.stock}');
    _images.addAll(p?.galleryImages ?? const []);
    _badge = (p?.badge == 'promo' || p?.badge == 'flash') ? p?.badge : null;
    if (p != null) {
      for (final e in p.specs.entries) {
        _specs.add(_SpecField(e.key, e.value));
      }
    }
    _categoryId = p?.categoryId;
    if (_categoryId != null &&
        !widget.categories.any((c) => c.id == _categoryId)) {
      _categoryId = null;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _oldPriceCtrl.dispose();
    _stockCtrl.dispose();
    for (final s in _specs) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_images.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'max_images'))),
      );
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      var mime = 'image/jpeg';
      if (bytes.length > 4 && bytes[0] == 0x89 && bytes[1] == 0x50) {
        mime = 'image/png';
      } else if (bytes.length > 12 &&
          String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF') {
        mime = 'image/webp';
      }
      final uri = 'data:$mime;base64,${base64Encode(bytes)}';
      if (uri.length > 800000) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'image_too_large'))),
          );
        }
        return;
      }
      if (mounted) setState(() => _images.add(uri));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'image_pick_error'))),
        );
      }
    }
  }

  Future<void> _addImageUrl() async {
    final ctrl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'image_url_title')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: tr(ctx, 'image_url')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(tr(ctx, 'add')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    final value = url?.trim() ?? '';
    if (value.isEmpty) return;
    if (_images.length >= 4) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'max_images'))),
        );
      }
      return;
    }
    setState(() => _images.add(value));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'choose_category'))),
      );
      return;
    }
    setState(() => _saving = true);
    final specs = <String, String>{};
    for (final s in _specs) {
      final k = s.keyCtrl.text.trim();
      final v = s.valueCtrl.text.trim();
      if (k.isNotEmpty && v.isNotEmpty) specs[k] = v;
    }
    final oldPrice =
        double.tryParse(_oldPriceCtrl.text.trim().replaceAll(',', '.'));
    final product = Product(
      id: widget.product?.id ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price:
          double.tryParse(_priceCtrl.text.trim().replaceAll(',', '.')) ?? 0,
      categoryId: _categoryId!,
      imageUrl: _images.isNotEmpty ? _images.first : '',
      stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
      oldPrice: oldPrice != null && oldPrice > 0 ? oldPrice : null,
      badge: _badge,
      images: List<String>.from(_images),
      specs: specs,
    );
    try {
      final service = CatalogService();
      if (widget.product == null) {
        await service.addProduct(product);
      } else {
        await service.updateProduct(product);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'save_error'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return AlertDialog(
      title: Text(tr(context, isEdit ? 'edit_product' : 'new_product')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(labelText: tr(context, 'product_name')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? tr(context, 'name_required_short')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: tr(context, 'description')),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration:
                            InputDecoration(labelText: tr(context, 'price_mad')),
                        validator: (v) {
                          final price = double.tryParse(
                              (v ?? '').trim().replaceAll(',', '.'));
                          if (price == null || price <= 0) {
                            return tr(context, 'price_invalid');
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _oldPriceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration:
                            InputDecoration(labelText: tr(context, 'old_price')),
                        validator: (v) {
                          final raw = (v ?? '').trim();
                          if (raw.isEmpty) return null;
                          final value =
                              double.tryParse(raw.replaceAll(',', '.'));
                          if (value == null || value <= 0) {
                            return tr(context, 'price_invalid');
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            InputDecoration(labelText: tr(context, 'stock')),
                        validator: (v) {
                          final stock = int.tryParse((v ?? '').trim());
                          if (stock == null || stock < 0) {
                            return tr(context, 'stock_invalid');
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _badge ?? '',
                        decoration:
                            InputDecoration(labelText: tr(context, 'badge_label')),
                        items: [
                          DropdownMenuItem(
                              value: '', child: Text(tr(context, 'badge_none'))),
                          DropdownMenuItem(
                              value: 'promo',
                              child: Text(tr(context, 'badge_promo'))),
                          DropdownMenuItem(
                              value: 'flash',
                              child: Text(tr(context, 'badge_flash'))),
                        ],
                        onChanged: (v) => setState(
                            () => _badge = (v == null || v.isEmpty) ? null : v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration:
                      InputDecoration(labelText: tr(context, 'category_field')),
                  items: [
                    for (final c in widget.categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
                const SizedBox(height: 14),
                Text(
                  tr(context, 'product_images'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                if (_images.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _images.length; i++)
                        Stack(
                          children: [
                            SizedBox(
                              width: 72,
                              height: 72,
                              child: NetworkImageWithLoader(
                                _images[i],
                                radius: 10,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _images.removeAt(i)),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: const Icon(Icons.close,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library_outlined, size: 17),
                      label: Text(tr(context, 'add_image')),
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 38)),
                    ),
                    OutlinedButton.icon(
                      onPressed: _addImageUrl,
                      icon: const Icon(Icons.link_rounded, size: 17),
                      label: Text(tr(context, 'add_image_url')),
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 38)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  tr(context, 'specs'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _specs.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _specs[i].keyCtrl,
                            decoration: InputDecoration(
                                labelText: tr(context, 'spec_key'),
                                isDense: true),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _specs[i].valueCtrl,
                            decoration: InputDecoration(
                                labelText: tr(context, 'spec_value'),
                                isDense: true),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _specs.removeAt(i).dispose();
                          }),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _specs.add(_SpecField('', ''))),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(tr(context, 'add_spec')),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(tr(context, 'cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(tr(context, isEdit ? 'save' : 'add')),
        ),
      ],
    );
  }
}

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab();

  Future<void> _openDialog(BuildContext context,
      {ProductCategory? category}) async {
    final ctrl = TextEditingController(text: category?.name ?? '');
    final service = CatalogService();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
            tr(context, category == null ? 'new_category' : 'edit_category')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: tr(ctx, 'category_name')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              if (category == null) {
                await service.addCategory(name);
              } else {
                await service.renameCategory(category.id, name);
              }
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: Text(tr(ctx, 'save')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(category == null
              ? tr(context, 'category_added')
              : tr(context, 'category_updated')),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context, ProductCategory category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'delete_category_title')),
        content: Text(tr(context, 'delete_category_msg')
            .replaceAll('{name}', category.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'cancel')),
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
    await CatalogService().deleteCategory(category.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'category_deleted'))),
      );
    }
  }

  Future<void> _seedDefaults(BuildContext context) async {
    final service = CatalogService();
    for (final c in techCategories) {
      await service.addCategory(c.name);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(tr(context, 'categories_created'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = CatalogService();
    return StreamBuilder<List<ProductCategory>>(
      stream: service.categoriesStream(),
      builder: (context, snap) {
        final categories = snap.data ?? [];
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openDialog(context),
            icon: const Icon(Icons.add),
            label: Text(tr(context, 'tab_categories')),
          ),
          body: categories.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tr(context, 'no_categories'),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _seedDefaults(context),
                          icon: const Icon(Icons.auto_awesome),
                          label: Text(tr(context, 'create_default_categories')),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final c = categories[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(categoryIcon(c.name)),
                        title: Text(c.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: tr(context, 'edit'),
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _openDialog(context, category: c),
                            ),
                            IconButton(
                              tooltip: tr(context, 'delete_confirm'),
                              icon: Icon(Icons.delete_outline,
                                  color: Theme.of(context).colorScheme.error),
                              onPressed: () => _delete(context, c),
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

class _ReturnsTab extends StatelessWidget {
  const _ReturnsTab();

  @override
  Widget build(BuildContext context) {
    final service = ReturnsService();
    return StreamBuilder<List<ReturnRequest>>(
      stream: service.allReturns(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final returns = snap.data ?? [];
        if (returns.isEmpty) {
          return Center(child: Text(tr(context, 'no_returns_admin')));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: returns.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final r = returns[i];
            final pending = r.status == 'en attente';
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.productName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: pending
                                ? const Color(0xFFF59E0B).withValues(alpha: .14)
                                : (r.status == 'approuvé'
                                    ? const Color(0xFF10B981).withValues(alpha: .14)
                                    : const Color(0xFFEF4444).withValues(alpha: .14)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            r.status,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: pending
                                  ? const Color(0xFFF59E0B)
                                  : (r.status == 'approuvé'
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFEF4444)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr(context, 'client_label')
                          .replaceAll('{name}', r.userName.isEmpty ? r.userId : r.userName),
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr(context, 'order_prefix').replaceAll(
                          '{id}',
                          r.orderId.length > 8
                              ? r.orderId.substring(0, 8).toUpperCase()
                              : r.orderId.toUpperCase()),
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Text(r.reason),
                    if (pending) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () async {
                                await service.updateStatus(r.id, 'approuvé');
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(tr(context, 'return_approved'))),
                                  );
                                }
                              },
                              child: Text(tr(context, 'approve')),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                await service.updateStatus(r.id, 'refusé');
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(tr(context, 'return_refused'))),
                                  );
                                }
                              },
                              child: Text(tr(context, 'refuse')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab();

  @override
  Widget build(BuildContext context) {
    final service = ReviewsService();
    return StreamBuilder<List<ProductReview>>(
      stream: service.allReviews(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reviews = snap.data ?? [];
        if (reviews.isEmpty) {
          return Center(child: Text(tr(context, 'no_reviews_admin')));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final r = reviews[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.userName.isEmpty ? tr(context, 'client_label').replaceAll('{name}', 'Client') : r.userName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Row(
                          children: [
                            for (int s = 1; s <= 5; s++)
                              Icon(
                                s <= r.rating.round()
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 16,
                                color: const Color(0xFFF59E0B),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.productId,
                      style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Text(r.comment),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _confirmDelete(context, service, r.id),
                        icon: const Icon(Icons.delete_outline_rounded, size: 17),
                        label: Text(tr(context, 'delete')),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, ReviewsService service, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'delete_review_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(context, 'delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await service.deleteReview(id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'review_deleted'))),
      );
    }
  }
}

class _CouponsTab extends StatelessWidget {
  const _CouponsTab();

  @override
  Widget build(BuildContext context) {
    final service = CouponsService();
    return StreamBuilder<List<Coupon>>(
      stream: service.couponsStream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final coupons = snap.data ?? [];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _showCouponDialog(context, service),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(tr(context, 'coupon_add')),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                ),
              ),
            ),
            Expanded(
              child: coupons.isEmpty
                  ? Center(child: Text(tr(context, 'no_coupons')))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: coupons.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final c = coupons[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.local_offer_outlined),
                            title: Text(c.code,
                                style:
                                    const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                '${tr(context, 'coupon_percent')}: ${c.percent.toStringAsFixed(0)}% • ${tr(context, c.active ? 'coupon_active' : 'coupon_inactive')}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Switch(
                                  value: c.active,
                                  onChanged: (v) => service.save(Coupon(
                                      code: c.code, percent: c.percent, active: v)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  onPressed: () async {
                                    await service.delete(c.code);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                tr(context, 'coupon_deleted'))),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCouponDialog(
      BuildContext context, CouponsService service) async {
    final codeCtrl = TextEditingController();
    final percentCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'coupon_new')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: tr(context, 'coupon_code')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: percentCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  InputDecoration(labelText: tr(context, 'coupon_percent')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(context, 'save')),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final code = codeCtrl.text.trim().toUpperCase();
    final percent = double.tryParse(percentCtrl.text.replaceAll(',', '.'));
    if (code.isEmpty || percent == null || percent <= 0 || percent > 100) return;
    await service.save(Coupon(code: code, percent: percent, active: true));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'coupon_saved'))),
      );
    }
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  static const List<String> _statuses = [
    'en attente',
    'en préparation',
    'expédiée',
    'livrée',
    'annulée',
  ];

  Future<void> _exportOrders(
      BuildContext context, List<Order> orders) async {
    try {
      await OrderPdfService().shareOrders(
        orders,
        languageCode: Localizations.localeOf(context).languageCode,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'pdf_error'))),
        );
      }
    }
  }

  Future<void> _exportOrder(BuildContext context, Order order) async {
    try {
      await OrderPdfService().shareOrder(
        order,
        languageCode: Localizations.localeOf(context).languageCode,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'pdf_error'))),
        );
      }
    }
  }

  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return tr(context, 'date_pending');
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final service = OrdersService();
    return StreamBuilder<List<Order>>(
      stream: service.allOrders(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text(tr(context, 'load_orders_error')));
        }
        final orders = snap.data ?? [];
        if (orders.isEmpty) {
          return Center(child: Text(tr(context, 'no_orders_admin')));
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _exportOrders(context, orders),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: Text(tr(context, 'export_pdf')),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42)),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 130),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final order = orders[i];
                  final shortId = order.id.length > 8
                      ? order.id.substring(0, 8).toUpperCase()
                      : order.id.toUpperCase();
                  final statuses = {..._statuses, order.status}.toList();
                  final subtotal = order.items.fold<double>(
                      0, (totalValue, item) => totalValue + item.subtotal);
                  final itemCount = order.items.fold<int>(
                      0, (totalValue, item) => totalValue + item.quantity);
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr(context, 'order_prefix')
                                      .replaceAll('{id}', shortId),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                '${order.total.toStringAsFixed(2)} MAD',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.schedule_rounded,
                                  size: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  '${tr(context, 'order_date')}: ${_formatDate(context, order.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(context, 'client_label').replaceAll(
                                '{name}',
                                order.userName.isEmpty
                                    ? order.userId
                                    : order.userName),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${tr(context, 'customer_id')}: ${order.userId}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          if (order.phone.isNotEmpty)
                            Text('${tr(context, 'phone')}: ${order.phone}'),
                          if (order.address.isNotEmpty)
                            Text(
                                '${tr(context, 'delivery_info')}: ${order.address}${order.city.isEmpty ? '' : ', ${order.city}'}'),
                          if (order.paymentMethod.isNotEmpty)
                            Text(
                                '${tr(context, 'payment_label')}: ${order.paymentMethod}'),
                          const SizedBox(height: 4),
                          Text(
                            tr(context, 'items_count')
                                .replaceAll('{count}', '$itemCount'),
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          const Divider(height: 20),
                          for (final item in order.items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.quantity} × ${item.name}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${item.subtotal.toStringAsFixed(2)} MAD',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${tr(context, 'subtotal')}: ${subtotal.toStringAsFixed(2)} MAD',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          if (order.discount > 0)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${tr(context, 'discount')} (${order.promoCode}): -${order.discount.toStringAsFixed(2)} MAD',
                                style: const TextStyle(
                                    fontSize: 11, color: Color(0xFF10B981)),
                              ),
                            ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${tr(context, 'shipping')}: ${order.shipping == 0 ? tr(context, 'ship_free') : '${order.shipping.toStringAsFixed(2)} MAD'}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: statuses.contains(order.status)
                                ? order.status
                                : statuses.first,
                            decoration: InputDecoration(
                                labelText: tr(context, 'status_field')),
                            items: [
                              for (final status in statuses)
                                DropdownMenuItem(
                                    value: status, child: Text(status)),
                            ],
                            onChanged: (value) {
                              if (value != null && value != order.status) {
                                service.updateStatus(order.id, value);
                              }
                            },
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _exportOrder(context, order),
                              icon: const Icon(
                                  Icons.picture_as_pdf_outlined,
                                  size: 17),
                              label: Text(tr(context, 'download_receipt')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NotificationsTab extends StatefulWidget {
  const _NotificationsTab();

  @override
  State<_NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<_NotificationsTab> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _service = NotificationsService();
  String _type = 'discount';
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'announcement_required'))),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await _service.publishAnnouncement(
        title: _titleCtrl.text,
        body: _bodyCtrl.text,
        type: _type,
      );
      _titleCtrl.clear();
      _bodyCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'announcement_sent'))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'announcement_error'))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: primaryColor.withValues(alpha: .16)),
          ),
          child: Row(
            children: [
              const Icon(Icons.campaign_outlined, color: primaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr(context, 'announcement_hint'),
                  style: TextStyle(fontSize: 12, height: 1.4, color: palette.muted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: InputDecoration(labelText: tr(context, 'notification_type')),
          items: [
            for (final type in const ['discount', 'store', 'system'])
              DropdownMenuItem(
                value: type,
                child: Text(tr(context, 'notify_$type')),
              ),
          ],
          onChanged: (value) => setState(() => _type = value ?? 'discount'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _titleCtrl,
          maxLength: 70,
          decoration: InputDecoration(labelText: tr(context, 'notification_title')),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _bodyCtrl,
          maxLines: 4,
          maxLength: 240,
          decoration: InputDecoration(labelText: tr(context, 'notification_message')),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _sending ? null : _send,
          icon: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined, size: 18),
          label: Text(tr(context, 'send_notification')),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }
}

class _StatsTab extends StatelessWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context) {
    final service = CatalogService();
    return StreamBuilder<List<Product>>(
      stream: service.productsStream(),
      builder: (context, productSnap) {
        return StreamBuilder<List<Order>>(
          stream: OrdersService().allOrders(),
          builder: (context, orderSnap) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, userSnap) {
                if (productSnap.connectionState == ConnectionState.waiting ||
                    orderSnap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = productSnap.data ?? [];
                final orders = orderSnap.data ?? [];
                final users = userSnap.data?.docs.length ?? 0;
                final revenue = orders
                    .where((o) => o.status != 'annulée')
                    .fold<double>(0, (acc, o) => acc + o.total);
                final pending = orders
                    .where((o) => o.status == 'en attente')
                    .length;
                final cards = [
                  (Icons.inventory_2_outlined, '${products.length}',
                      tr(context, 'stat_products'), const Color(0xFF7B61FF)),
                  (Icons.receipt_long_outlined, '${orders.length}',
                      tr(context, 'stat_orders'), const Color(0xFF3B82F6)),
                  (Icons.payments_outlined,
                      '${revenue.toStringAsFixed(0)} MAD',
                      tr(context, 'stat_revenue'), const Color(0xFF10B981)),
                  (Icons.hourglass_empty_rounded, '$pending',
                      tr(context, 'stat_pending'), const Color(0xFFF59E0B)),
                  (Icons.people_outline_rounded, '$users',
                      tr(context, 'stat_users'), const Color(0xFFEC4899)),
                ];
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.45,
                  ),
                  itemCount: cards.length,
                  itemBuilder: (context, i) {
                    final card = cards[i];
                    final scheme = Theme.of(context).colorScheme;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(card.$1, color: card.$4, size: 24),
                            Text(
                              card.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              card.$3,
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
