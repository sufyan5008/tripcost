import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/calculator.dart';
import '../core/display.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/saved_trip.dart';
import '../models/settings.dart';
import '../models/vehicle.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/unit_menus.dart';
import '../widgets/vehicle_picker.dart';
import 'vehicle_form_screen.dart';

class TripScreen extends StatefulWidget {
  const TripScreen({super.key});

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> with AutomaticKeepAliveClientMixin {
  final _distance = TextEditingController();
  final _price = TextEditingController();
  String? _vehicleId;
  bool _roundTrip = false;
  int _people = 1;
  ChargeSource _source = ChargeSource.home;

  /// Tracks which stored price the price field was filled from.
  String? _priceSignature;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _distance.dispose();
    _price.dispose();
    super.dispose();
  }

  void _syncPrice(Vehicle v, AppSettings s) {
    final shown = s.displayPrice(v, _source);
    final sig = '${v.id}|$shown|${_source.name}|${s.volumeUnit.name}';
    if (sig != _priceSignature) {
      _priceSignature = sig;
      _price.text = editable(shown);
    }
  }

  Future<void> _saveTrip(Vehicle v, TripEstimate e, AppSettings s) async {
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final c = TextEditingController();
        return AlertDialog(
          title: const Text('Save trip'),
          content: TextField(
            controller: c,
            autofocus: true,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Trip name (optional)', hintText: 'e.g. Weekend at the lake'),
            onSubmitted: (val) => Navigator.pop(ctx, val),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (name == null || !mounted) return;
    final state = AppScope.read(context);
    await state.addTrip(SavedTrip(
      id: AppState.newId(),
      createdAt: DateTime.now(),
      title: name.trim().isEmpty ? '${s.distance(e.distanceKm)} trip' : name.trim(),
      vehicleName: v.name,
      energy: v.energy,
      distanceKm: e.distanceKm,
      roundTrip: _roundTrip,
      people: e.people,
      totalCost: e.totalCost,
      energyUsed: e.energyUsed,
      currencySymbol: s.currencySymbol,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Trip saved to history')));
  }

  void _share(Vehicle v, TripEstimate e, AppSettings s) {
    final b = StringBuffer()
      ..writeln('Trip cost estimate')
      ..writeln('Vehicle: ${v.name}')
      ..writeln('Distance: ${s.distance(e.distanceKm)}${_roundTrip ? ' (round trip)' : ''}')
      ..writeln('${v.isElectric ? 'Energy' : 'Fuel'}: ${s.energy(e)}')
      ..writeln('Total: ${s.cost(e.totalCost)}');
    if (e.people > 1) b.writeln('Split ${e.people} ways: ${s.cost(e.perPerson)} each');
    b.write('\nCalculated with TripTally');
    SharePlus.instance.share(ShareParams(text: b.toString(), subject: 'Trip cost estimate'));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = AppScope.of(context);
    final s = state.settings;
    final t = Theme.of(context);

    if (state.vehicles.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.directions_car_filled_rounded,
            title: 'Add your first vehicle',
            message: 'Save your car, bike or EV once, with its mileage and price, and every trip estimate takes seconds.',
            actionLabel: 'Add vehicle',
            onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleFormScreen())),
          ),
        ),
      );
    }

    final v = state.vehicleById(_vehicleId) ?? state.defaultVehicle!;
    _syncPrice(v, s);

    final oneWayKm = s.distanceUnit.toKm(parseNum(_distance.text));
    final priceDisplay = parseNum(_price.text);
    final e = TripCalculator.estimate(
      vehicle: v,
      oneWayKm: oneWayKm,
      roundTrip: _roundTrip,
      people: _people,
      unitPrice: s.canonicalPrice(v, priceDisplay),
      source: _source,
      chargingLossPercent: s.chargingLossPercent,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        VehiclePicker(
          selected: v,
          onChanged: (nv) => setState(() {
            _vehicleId = nv.id;
            if (!nv.isElectric) _source = ChargeSource.home;
          }),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NumberField(
                  controller: _distance,
                  label: 'Distance (one way)',
                  hint: 'e.g. 120',
                  unit: const DistanceUnitMenu(),
                  icon: Icons.straighten_rounded,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: const Text('Round trip'),
                  subtitle: const Text('Include the journey back'),
                  secondary: const Icon(Icons.sync_alt_rounded),
                  value: _roundTrip,
                  onChanged: (val) => setState(() => _roundTrip = val),
                ),
                if (v.isElectric && v.hasPublicPrice) ...[
                  const SizedBox(height: 4),
                  SegmentedButton<ChargeSource>(
                    segments: const [
                      ButtonSegment(value: ChargeSource.home, icon: Icon(Icons.home_outlined), label: Text('Home charging')),
                      ButtonSegment(
                        value: ChargeSource.public,
                        icon: Icon(Icons.ev_station_outlined),
                        label: Text('Public charging'),
                      ),
                    ],
                    selected: {_source},
                    onSelectionChanged: (val) => setState(() => _source = val.first),
                  ),
                  const SizedBox(height: 14),
                ] else
                  const SizedBox(height: 8),
                NumberField(
                  controller: _price,
                  label: v.isElectric ? 'Electricity price' : 'Fuel price today',
                  prefix: s.currencySymbol,
                  suffix: s.priceSuffix(v),
                  unit: v.isElectric ? null : const VolumeUnitMenu(),
                  icon: v.isElectric ? Icons.electric_bolt_rounded : Icons.local_gas_station_outlined,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                Stepper2(
                  label: 'People sharing',
                  caption: 'Split the cost equally',
                  icon: Icons.group_outlined,
                  value: _people,
                  max: 50,
                  onChanged: (p) => setState(() => _people = p),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (e.isValid)
          _ResultCard(
            vehicle: v,
            estimate: e,
            settings: s,
            onSave: () => _saveTrip(v, e, s),
            onShare: () => _share(v, e, s),
          )
        else
          _Placeholder(
            text: oneWayKm <= 0
                ? 'Enter a distance to see the cost.'
                : 'Enter a price to see the cost.',
          ),
        const EstimateNote(),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Text(
            'Efficiency used: ${s.efficiency(v)}',
            style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.calculate_outlined, size: 36, color: t.colorScheme.primary),
          const SizedBox(height: 10),
          Text(text, textAlign: TextAlign.center, style: t.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.vehicle,
    required this.estimate,
    required this.settings,
    required this.onSave,
    required this.onShare,
  });

  final Vehicle vehicle;
  final TripEstimate estimate;
  final AppSettings settings;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final e = estimate;
    final s = settings;
    final accent = energyColor(vehicle.isElectric);

    final tiles = <Widget>[
      StatTile(
        label: vehicle.isElectric ? 'Energy needed' : 'Fuel needed',
        value: s.energy(e),
        icon: vehicle.isElectric ? Icons.bolt_rounded : Icons.local_gas_station_rounded,
        color: accent,
      ),
      StatTile(label: 'Total distance', value: s.distance(e.distanceKm), icon: Icons.route_rounded),
      StatTile(label: 'Cost per ${s.distanceUnit.short}', value: s.costPerDistance(e.costPerKm), icon: Icons.trending_up_rounded),
      if (e.isElectric && e.batteryPercent != null) ...[
        StatTile(
          label: 'Battery used',
          value: e.batteryPercent! > 100 ? '${num0(e.batteryPercent!)}% (over 1 charge)' : '${num0(e.batteryPercent!)}%',
          icon: Icons.battery_5_bar_rounded,
          color: accent,
        ),
        StatTile(
          label: 'Charging stops',
          value: e.chargingStops == 0 ? 'None needed' : '~${e.chargingStops}',
          icon: Icons.ev_station_rounded,
          color: accent,
        ),
      ] else
        StatTile(label: 'People', value: '${e.people}', icon: Icons.group_rounded),
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.brand, Color.lerp(AppColors.brand, accent, 0.45)!],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated trip cost',
                    style: t.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.cost(e.totalCost),
                    style: t.textTheme.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                if (e.people > 1) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.group_rounded, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${s.cost(e.perPerson)} each · ${e.people} people',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(14), child: StatGrid(children: tiles)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onShare,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                    onPressed: onSave,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Save trip'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
