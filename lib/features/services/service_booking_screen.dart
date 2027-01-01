import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';
import 'service_data.dart';

class ServiceBookingScreen extends StatefulWidget {
  final ServiceItem service;
  const ServiceBookingScreen({super.key, required this.service});

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  late final TextEditingController _emailCtrl;
  final _deviceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  StoreLocation? _store;
  DateTime? _date;
  TimeOfDay? _time;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(
        text: context.read<AuthProvider>().user?.email ?? '');
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _deviceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _confirm() {
    final formOk = _formKey.currentState!.validate();
    if (!formOk) return;
    if (_store == null || _date == null || _time == null) {
      setState(() => _submitted = true);
      return;
    }
    setState(() => _submitted = false);
    showDialog<void>(
      context: context,
      builder: (ctx) {
        String two(int v) => v.toString().padLeft(2, '0');
        final dateStr =
            '${two(_date!.day)}/${two(_date!.month)}/${_date!.year}';
        final timeStr = '${two(_time!.hour)}:${two(_time!.minute)}';
        return AlertDialog(
          title: const Text('Réservation confirmée'),
          content: Text(
            '${widget.service.name}\n'
            '${_store!.city} – ${_store!.mall}\n'
            '$dateStr à $timeStr\n'
            'Appareil : ${_deviceCtrl.text}',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/catalog');
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final formOk = _store != null && _date != null && _time != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.service.name),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Row(
                      children: [
                        Icon(widget.service.icon, color: primaryColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.service.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(widget.service.price,
                                  style: const TextStyle(
                                      fontSize: 12, color: primaryColor)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                const Text('Magasin',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<StoreLocation>(
                  initialValue: _store,
                  decoration: InputDecoration(
                    errorText: _submitted && _store == null
                        ? 'Veuillez choisir un magasin'
                        : null,
                  ),
                  items: [
                    for (final s in storeLocations)
                      DropdownMenuItem(
                        value: s,
                        child: Text('${s.city} – ${s.mall}'),
                      ),
                  ],
                  onChanged: (v) => setState(() => _store = v),
                ),
                const SizedBox(height: defaultPadding),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined,
                            size: 17),
                        label: Text(_date == null
                            ? 'Choisir une date'
                            : '${_date!.day}/${_date!.month}/${_date!.year}'),
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.access_time, size: 17),
                        label: Text(_time == null
                            ? 'Choisir une heure'
                            : _time!.format(context)),
                      ),
                    ),
                  ],
                ),
                if (_submitted && !formOk) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Veuillez choisir un magasin, une date et une heure.',
                    style: TextStyle(color: errorColor, fontSize: 12),
                  ),
                ],
                const SizedBox(height: defaultPadding),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Nom'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Requis' : null,
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: TextFormField(
                        controller: _lastNameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Prénom'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Requis' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Téléphone'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requis' : null,
                ),
                const SizedBox(height: defaultPadding),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration:
                      const InputDecoration(labelText: 'Email'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Requis';
                    if (!v.contains('@')) return 'Email invalide';
                    return null;
                  },
                ),
                const SizedBox(height: defaultPadding),
                TextFormField(
                  controller: _deviceCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Appareil concerné'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requis' : null,
                ),
                const SizedBox(height: defaultPadding),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description (optionnel)',
                    hintText: 'Décrivez votre problème...',
                  ),
                ),
                const SizedBox(height: defaultPadding * 1.5),
                ElevatedButton(
                  onPressed: _confirm,
                  child: const Text('Confirmer la réservation'),
                ),
                const SizedBox(height: defaultPadding / 2),
                Center(
                  child: Text(
                    'Vos informations servent uniquement à traiter votre demande.',
                    style: TextStyle(fontSize: 11, color: palette.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
