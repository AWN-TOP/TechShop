import 'package:material_ui/material_ui.dart';

import '../catalog/catalog_service.dart';
import '../catalog/category_constants.dart';
import '../catalog/demo_products.dart';
import '../catalog/models/category.dart';
import '../catalog/models/product.dart';
import '../orders/order_model.dart';
import '../orders/orders_service.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration',
              style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Produits'),
              Tab(text: 'Catégories'),
              Tab(text: 'Commandes'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ProductsTab(),
            _CategoriesTab(),
            _OrdersTab(),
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
    var added = 0;
    for (final demo in demoProducts) {
      final categoryId = byName[demo.category.toLowerCase()];
      if (categoryId == null) continue;
      await service.addProduct(Product(
        id: '',
        name: demo.name,
        description: demo.description,
        price: demo.price,
        categoryId: categoryId,
        imageUrl: demo.imageUrl,
        stock: demo.stock,
      ));
      added++;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$added produits de démo ajoutés')),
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
          content: Text(product == null
              ? 'Produit ajouté avec succès'
              : 'Produit modifié avec succès'),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context, Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer le produit ?'),
        content: Text('"${product.name}" sera définitivement supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await CatalogService().deleteProduct(product.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produit supprimé')),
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
                label: const Text('Produit'),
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
                                  ? 'Créez d\'abord les catégories dans l\'onglet Catégories.'
                                  : 'Aucun produit. Ajoutez-en avec le bouton +.',
                              textAlign: TextAlign.center,
                            ),
                            if (categories.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _seedDemoProducts(context, categories),
                                icon: const Icon(Icons.auto_awesome),
                                label: const Text(
                                    'Ajouter les produits de démo'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: products.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final p = products[i];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    child: p.imageUrl.trim().isEmpty
                                        ? const Icon(Icons.image_outlined,
                                            color: Colors.black26)
                                        : Image.network(
                                            p.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                    Icons.broken_image_outlined,
                                                    color: Colors.black26),
                                          ),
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
                                        '${p.price.toStringAsFixed(2)} MAD • ${categoryName[p.categoryId] ?? 'Sans catégorie'} • Stock ${p.stock}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Modifier',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _openForm(context, categories, product: p),
                                ),
                                IconButton(
                                  tooltip: 'Supprimer',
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

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _imageCtrl;
  String? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
        text: p == null ? '' : p.price.toStringAsFixed(2));
    _stockCtrl = TextEditingController(text: p == null ? '' : '${p.stock}');
    _imageCtrl = TextEditingController(text: p?.imageUrl ?? '');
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
    _stockCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir une catégorie.')),
      );
      return;
    }
    setState(() => _saving = true);
    final product = Product(
      id: widget.product?.id ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price:
          double.tryParse(_priceCtrl.text.trim().replaceAll(',', '.')) ?? 0,
      categoryId: _categoryId!,
      imageUrl: _imageCtrl.text.trim(),
      stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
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
          const SnackBar(content: Text('Erreur lors de l\'enregistrement.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return AlertDialog(
      title: Text(isEdit ? 'Modifier le produit' : 'Nouveau produit'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nom'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nom obligatoire'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Prix (MAD)'),
                  validator: (v) {
                    final price = double.tryParse(
                        (v ?? '').trim().replaceAll(',', '.'));
                    if (price == null || price <= 0) {
                      return 'Prix invalide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  validator: (v) {
                    final stock = int.tryParse((v ?? '').trim());
                    if (stock == null || stock < 0) return 'Stock invalide';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'URL de l\'image (optionnel)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Catégorie'),
                  items: [
                    for (final c in widget.categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEdit ? 'Enregistrer' : 'Ajouter'),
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
            category == null ? 'Nouvelle catégorie' : 'Modifier la catégorie'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom de la catégorie'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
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
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(category == null
              ? 'Catégorie ajoutée'
              : 'Catégorie modifiée'),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context, ProductCategory category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la catégorie ?'),
        content: Text('"${category.name}" sera supprimée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await CatalogService().deleteCategory(category.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catégorie supprimée')),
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
        const SnackBar(
            content: Text('Catégories TechShop créées avec succès')),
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
            label: const Text('Catégorie'),
          ),
          body: categories.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Aucune catégorie. Ajoutez-en avec le bouton +.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _seedDefaults(context),
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text(
                              'Créer les catégories TechShop par défaut'),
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
                              tooltip: 'Modifier',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _openDialog(context, category: c),
                            ),
                            IconButton(
                              tooltip: 'Supprimer',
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

class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  static const List<String> _statuses = [
    'en attente',
    'en préparation',
    'expédiée',
    'livrée',
    'annulée',
  ];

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
          return const Center(child: Text('Impossible de charger les commandes.'));
        }
        final orders = snap.data ?? [];
        if (orders.isEmpty) {
          return const Center(child: Text('Aucune commande pour le moment.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final order = orders[i];
            final shortId = order.id.length > 8
                ? order.id.substring(0, 8).toUpperCase()
                : order.id.toUpperCase();
            final statuses = {..._statuses, order.status}.toList();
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
                            'Commande #$shortId',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          '${order.total.toStringAsFixed(2)} MAD',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Client : ${order.userName.isEmpty ? order.userId : order.userName}',
                    ),
                    const SizedBox(height: 8),
                    for (final item in order.items)
                      Text(
                        '${item.quantity} × ${item.name}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: statuses.contains(order.status)
                          ? order.status
                          : statuses.first,
                      decoration: const InputDecoration(labelText: 'Statut'),
                      items: [
                        for (final s in statuses)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (v) {
                        if (v != null && v != order.status) {
                          service.updateStatus(order.id, v);
                        }
                      },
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
}
