import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../cart/cart_provider.dart';
import '../catalog/models/product.dart';

class PcPart {
  final String name;
  final double price;
  const PcPart(this.name, this.price);
}

class PcComponent {
  final String id;
  final String label;
  final IconData icon;
  final bool optional;
  final String? dependsOn;
  final List<PcPart> parts;

  const PcComponent({
    required this.id,
    required this.label,
    required this.icon,
    this.optional = false,
    this.dependsOn,
    required this.parts,
  });
}

const List<PcComponent> essentialComponents = [
  PcComponent(
    id: 'cpu',
    label: 'Processeur',
    icon: Icons.memory,
    parts: [
      PcPart('Intel Core i5-14400F', 1299),
      PcPart('AMD Ryzen 5 7600', 1599),
      PcPart('AMD Ryzen 7 7800X3D', 3299),
      PcPart('Intel Core i7-14700K', 3999),
    ],
  ),
  PcComponent(
    id: 'motherboard',
    label: 'Carte mère',
    icon: Icons.dashboard_customize_outlined,
    dependsOn: 'cpu',
    parts: [
      PcPart('MSI PRO B760M', 899),
      PcPart('Gigabyte B650M', 1099),
      PcPart('ASUS TUF Z790', 1899),
    ],
  ),
  PcComponent(
    id: 'ram',
    label: 'Mémoire vive',
    icon: Icons.sd_storage_outlined,
    optional: true,
    parts: [
      PcPart('16 Go DDR5 6000 MHz', 599),
      PcPart('32 Go DDR5 6000 MHz', 999),
      PcPart('64 Go DDR5 6000 MHz', 1899),
    ],
  ),
  PcComponent(
    id: 'gpu',
    label: 'Carte graphique',
    icon: Icons.videogame_asset_outlined,
    optional: true,
    parts: [
      PcPart('NVIDIA RTX 4060', 3199),
      PcPart('NVIDIA RTX 4070', 5299),
      PcPart('NVIDIA RTX 4080', 9999),
      PcPart('AMD RX 7800 XT', 4799),
    ],
  ),
  PcComponent(
    id: 'ssd',
    label: 'Stockage SSD',
    icon: Icons.storage_outlined,
    parts: [
      PcPart('512 Go NVMe', 399),
      PcPart('1 To NVMe', 649),
      PcPart('2 To NVMe', 1199),
    ],
  ),
];

const List<PcComponent> coolingComponents = [
  PcComponent(
    id: 'cooler',
    label: 'Refroidissement',
    icon: Icons.ac_unit,
    optional: true,
    dependsOn: 'cpu',
    parts: [
      PcPart('Ventirad tour', 249),
      PcPart('Watercooling AIO 240 mm', 699),
      PcPart('Watercooling AIO 360 mm', 1199),
    ],
  ),
  PcComponent(
    id: 'psu',
    label: 'Alimentation',
    icon: Icons.power_outlined,
    parts: [
      PcPart('650W 80+ Bronze', 499),
      PcPart('850W 80+ Gold', 799),
      PcPart('1000W 80+ Platinum', 1299),
    ],
  ),
  PcComponent(
    id: 'case',
    label: 'Boîtier',
    icon: Icons.door_sliding_outlined,
    dependsOn: 'motherboard',
    parts: [
      PcPart('Moyen tour', 399),
      PcPart('Grand tour vitré', 599),
      PcPart('Mini tour compact', 349),
    ],
  ),
];

class ConfiguratorScreen extends StatefulWidget {
  const ConfiguratorScreen({super.key});

  @override
  State<ConfiguratorScreen> createState() => _ConfiguratorScreenState();
}

class _ConfiguratorScreenState extends State<ConfiguratorScreen> {
  final Map<String, PcPart> _selected = {};

  List<PcComponent> get _all => [...essentialComponents, ...coolingComponents];

  double get _total =>
      _selected.values.fold(0, (acc, p) => acc + p.price);

  bool _dependsMet(PcComponent c) =>
      c.dependsOn == null || _selected.containsKey(c.dependsOn);

  bool get _ready => essentialComponents
      .where((c) => !c.optional)
      .every((c) => _selected.containsKey(c.id));

  Future<void> _choosePart(PcComponent component) async {
    final chosen = await showModalBottomSheet<PcPart>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final palette = ctx.palette;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                defaultPadding, 0, defaultPadding, defaultPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choisir : ${component.label}',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: palette.text)),
                const SizedBox(height: defaultPadding / 2),
                for (final part in component.parts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadius)),
                    title: Text(part.name,
                        style: TextStyle(color: palette.text)),
                    trailing: Text('${part.price.toStringAsFixed(0)} MAD',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: primaryColor)),
                    onTap: () => Navigator.pop(ctx, part),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (chosen != null) {
      setState(() => _selected[component.id] = chosen);
    }
  }

  void _addToCart() {
    final cpu = _selected['cpu']!;
    final parts = _selected.entries.map((e) => e.value).toList();
    final gpu = _selected['gpu'];
    final name =
        'PC sur mesure — ${cpu.name}${gpu != null ? ' + ${gpu.name}' : ''}';
    final description = parts.map((p) => '${p.name}: ${p.price.toStringAsFixed(0)} MAD').join('\n');
    final product = Product(
      id: 'build-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      price: _total,
      categoryId: '',
      imageUrl: '',
      stock: 1,
    );
    context.read<CartProvider>().addProduct(product);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PC configuré ajouté au panier')),
    );
    setState(() => _selected.clear());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.home_outlined, color: palette.text),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text(tr(context, 'configurateur')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            defaultPadding, defaultPadding, defaultPadding, 100),
        children: [
          const _SectionTitle('COMPOSANTS ESSENTIELS'),
          for (final c in essentialComponents) _ComponentCard(
            component: c,
            prerequisiteLabel: _prerequisiteLabel(c),
            dependsMet: _dependsMet(c),
            selected: _selected[c.id],
            onChoose: () => _choosePart(c),
            onRemove: () =>
                setState(() => _selected.remove(c.id)),
          ),
          const SizedBox(height: defaultPadding),
          const _SectionTitle('REFROIDISSEMENT, ALIMENTATION ET BOÎTIER'),
          for (final c in coolingComponents) _ComponentCard(
            component: c,
            prerequisiteLabel: _prerequisiteLabel(c),
            dependsMet: _dependsMet(c),
            selected: _selected[c.id],
            onChoose: () => _choosePart(c),
            onRemove: () =>
                setState(() => _selected.remove(c.id)),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(defaultPadding),
        decoration: BoxDecoration(
          color: palette.card,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text('Total',
                      style: TextStyle(color: palette.muted)),
                  const Spacer(),
                  Text('${_total.toStringAsFixed(0)} MAD',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: palette.text)),
                ],
              ),
              const SizedBox(height: defaultPadding / 1.5),
              ElevatedButton.icon(
                onPressed: _ready ? _addToCart : null,
                icon: const Icon(Icons.add_shopping_cart, size: 19),
                label: Text(_ready
                    ? 'Ajouter au panier'
                    : 'Complétez les composants requis'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _prerequisiteLabel(PcComponent c) {
    if (c.dependsOn == null) return null;
    final parent = _all.firstWhere((e) => e.id == c.dependsOn);
    return parent.label.toLowerCase();
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w800,
          color: palette.muted,
        ),
      ),
    );
  }
}

class _ComponentCard extends StatelessWidget {
  final PcComponent component;
  final String? prerequisiteLabel;
  final bool dependsMet;
  final PcPart? selected;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  const _ComponentCard({
    required this.component,
    required this.prerequisiteLabel,
    required this.dependsMet,
    required this.selected,
    required this.onChoose,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    String subtitle;
    if (!dependsMet) {
      subtitle = 'Choisissez d\'abord : $prerequisiteLabel';
    } else if (selected != null) {
      subtitle = '${selected!.name} — ${selected!.price.toStringAsFixed(0)} MAD';
    } else if (component.optional) {
      subtitle = 'Facultatif';
    } else {
      subtitle = 'À choisir';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(component.icon,
                    size: 21, color: palette.muted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(component.label,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        if (component.optional)
                          Text(' · optionnel',
                              style: TextStyle(
                                  fontSize: 11, color: palette.faint)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: palette.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (selected != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onRemove,
                      icon: Icon(Icons.close,
                          size: 18, color: palette.muted),
                    ),
                    OutlinedButton(
                      onPressed: dependsMet ? onChoose : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Modifier',
                          style: TextStyle(fontSize: 11)),
                    ),
                  ],
                )
              else if (!dependsMet)
                OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Choisir d\'abord',
                      style: TextStyle(fontSize: 11)),
                )
              else
                ElevatedButton(
                  onPressed: onChoose,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text('Ajouter',
                      style: TextStyle(fontSize: 11)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
