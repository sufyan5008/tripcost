import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/vehicle.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/unit_menus.dart';

/// Add or edit a vehicle. Pops with the saved [Vehicle].
class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.vehicle, this.initialEnergy});

  final Vehicle? vehicle;
  final EnergyType? initialEnergy;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _form = GlobalKey<FormState>();
  late EnergyType _energy;
  late VehicleBody _body;
  late FuelKind _fuelKind;

  final _name = TextEditingController();
  final _fuelEff = TextEditingController();
  final _fuelPrice = TextEditingController();
  final _evEff = TextEditingController();
  final _battery = TextEditingController();
  final _homePrice = TextEditingController();
  final _publicPrice = TextEditingController();

  bool _initialised = false;

  /// Text each field was pre-filled with from the saved vehicle. When the
  /// user switches units, untouched pre-filled values are converted so they
  /// keep describing the same vehicle; anything the user typed is left as is.
  final Map<TextEditingController, String> _prefilled = {};

  void _convert(TextEditingController c, double Function(double) f) {
    final original = _prefilled[c];
    if (original == null || c.text != original || original.isEmpty) return;
    final converted = editable(f(parseNum(original)));
    c.text = converted;
    _prefilled[c] = converted;
  }

  bool get _isEdit => widget.vehicle != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final s = AppScope.read(context).settings;
    final v = widget.vehicle;
    _energy = v?.energy ?? widget.initialEnergy ?? EnergyType.fuel;
    _body = v?.body ?? VehicleBody.car;
    _fuelKind = v?.fuelKind ?? FuelKind.petrol;
    if (v != null) {
      _name.text = v.name;
      _fuelEff.text = editable(s.fuelEconomyUnit.fromKmPerL(v.kmPerL));
      _fuelPrice.text = editable(s.volumeUnit.priceFromPerLitre(v.pricePerL));
      _evEff.text = editable(s.evEconomyUnit.fromKmPerKwh(v.kmPerKwh));
      _battery.text = editable(v.batteryKwh);
      _homePrice.text = editable(v.homePricePerKwh);
      _publicPrice.text = editable(v.publicPricePerKwh);
      for (final c in [_fuelEff, _fuelPrice, _evEff]) {
        _prefilled[c] = c.text;
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _fuelEff, _fuelPrice, _evEff, _battery, _homePrice, _publicPrice]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final state = AppScope.read(context);
    final s = state.settings;
    final base = widget.vehicle ??
        Vehicle(id: AppState.newId(), name: '', energy: _energy, body: _body);
    final name = _name.text.trim().isEmpty ? _defaultName() : _name.text.trim();

    final v = _energy == EnergyType.fuel
        ? base.copyWith(
            name: name,
            energy: _energy,
            body: _body,
            fuelKind: _fuelKind,
            kmPerL: s.fuelEconomyUnit.toKmPerL(parseNum(_fuelEff.text)),
            pricePerL: s.volumeUnit.pricePerLitre(parseNum(_fuelPrice.text)),
          )
        : base.copyWith(
            name: name,
            energy: _energy,
            body: _body,
            kmPerKwh: s.evEconomyUnit.toKmPerKwh(parseNum(_evEff.text)),
            batteryKwh: parseNum(_battery.text),
            homePricePerKwh: parseNum(_homePrice.text),
            publicPricePerKwh: parseNum(_publicPrice.text),
          );

    await state.upsertVehicle(v);
    if (mounted) Navigator.pop(context, v);
  }

  String _defaultName() {
    final kind = _energy == EnergyType.electric ? 'Electric' : _fuelKind.label.split(' ').first;
    return 'My $kind ${_body.label.split(' ').first.toLowerCase()}';
  }

  Future<void> _delete() async {
    final v = widget.vehicle!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete vehicle?'),
        content: Text('"${v.name}" will be removed from your garage. Saved trips stay in your history.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await AppScope.read(context).deleteVehicle(v.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    final t = Theme.of(context);
    final isEv = _energy == EnergyType.electric;
    final accent = energyColor(isEv);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit vehicle' : 'Add vehicle'),
        actions: [
          if (_isEdit)
            IconButton(tooltip: 'Delete vehicle', onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            const SectionTitle('Power source'),
            SegmentedButton<EnergyType>(
              segments: [
                for (final e in EnergyType.values)
                  ButtonSegment(value: e, icon: Icon(e.icon), label: Text(e == EnergyType.fuel ? 'Fuel' : 'Electric (EV)')),
              ],
              selected: {_energy},
              onSelectionChanged: (v) => setState(() => _energy = v.first),
            ),
            const SizedBox(height: 20),
            const SectionTitle('Details'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 30,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: _defaultName(),
                prefixIcon: const Icon(Icons.label_outline_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 14),
            Text('Type', style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final b in VehicleBody.values)
                  ChoiceChip(
                    avatar: Icon(b.icon, size: 18),
                    label: Text(b.label),
                    selected: _body == b,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _body = b),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (!isEv) ...[
              const SectionTitle('Fuel'),
              DropdownButtonFormField<FuelKind>(
                initialValue: _fuelKind,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Fuel type', prefixIcon: Icon(Icons.local_gas_station_rounded)),
                items: [for (final f in FuelKind.values) DropdownMenuItem(value: f, child: Text(f.label, overflow: TextOverflow.ellipsis))],
                onChanged: (f) => setState(() => _fuelKind = f ?? _fuelKind),
              ),
              const SizedBox(height: 14),
              NumberField(
                controller: _fuelEff,
                label: s.fuelEconomyUnit.isConsumption ? 'Fuel consumption' : 'Mileage (fuel economy)',
                unit: FuelEconomyUnitMenu(
                  onChanged: (a, b) => _convert(_fuelEff, (v) => b.fromKmPerL(a.toKmPerL(v))),
                ),
                icon: Icons.speed_rounded,
                helper: 'From your trip computer, fill-up records or the manufacturer.',
                validator: (v) => positiveNumber(v, what: 'mileage'),
              ),
              const SizedBox(height: 14),
              NumberField(
                controller: _fuelPrice,
                label: 'Fuel price',
                prefix: s.currencySymbol,
                unit: VolumeUnitMenu(
                  onChanged: (a, b) => _convert(_fuelPrice, (v) => b.priceFromPerLitre(a.pricePerLitre(v))),
                ),
                icon: Icons.payments_outlined,
                helper: 'You can update it any time on the Trip screen.',
                textInputAction: TextInputAction.done,
                validator: (v) => positiveNumber(v, what: 'a price'),
              ),
            ] else ...[
              const SectionTitle('Battery & efficiency'),
              NumberField(
                controller: _evEff,
                label: s.evEconomyUnit.isConsumption ? 'Energy consumption' : 'Efficiency',
                unit: EvEconomyUnitMenu(
                  onChanged: (a, b) => _convert(_evEff, (v) => b.fromKmPerKwh(a.toKmPerKwh(v))),
                ),
                icon: Icons.speed_rounded,
                helper: 'Shown in your car\'s energy screen or app.',
                validator: (v) => positiveNumber(v, what: 'efficiency'),
              ),
              const SizedBox(height: 14),
              NumberField(
                controller: _battery,
                label: 'Usable battery size (optional)',
                suffix: 'kWh',
                icon: Icons.battery_charging_full_rounded,
                helper: 'Used for battery % and charging-stop estimates.',
              ),
              const SizedBox(height: 24),
              const SectionTitle('Electricity price'),
              NumberField(
                controller: _homePrice,
                label: 'Home charging',
                prefix: s.currencySymbol,
                suffix: 'per kWh',
                icon: Icons.home_outlined,
                helper: 'Check your electricity bill for the unit rate.',
                validator: (v) => positiveNumber(v, what: 'a price'),
              ),
              const SizedBox(height: 14),
              NumberField(
                controller: _publicPrice,
                label: 'Public / fast charging (optional)',
                prefix: s.currencySymbol,
                suffix: 'per kWh',
                icon: Icons.ev_station_outlined,
                textInputAction: TextInputAction.done,
              ),
            ],
            const SizedBox(height: 20),
            _TipCard(isEv: isEv, color: accent),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(_isEdit ? 'Save changes' : 'Save vehicle'),
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.isEv, required this.color});
  final bool isEv;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final text = isEv
        ? 'Most electric cars use 13–20 kWh per 100 km (about 5–7.5 km/kWh). '
            'Electric scooters and bikes are far more efficient.'
        : 'Typical figures: small cars 14–20 km/L (33–47 mpg), SUVs 8–12 km/L, '
            'motorcycles 35–60 km/L. Your real mileage is usually a little lower than advertised.';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: t.textTheme.bodyMedium?.copyWith(height: 1.4))),
        ],
      ),
    );
  }
}
