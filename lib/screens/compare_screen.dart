import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/display.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/settings.dart';
import '../models/vehicle.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/unit_menus.dart';
import '../widgets/vehicle_picker.dart';
import 'vehicle_form_screen.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> with AutomaticKeepAliveClientMixin {
  final _distance = TextEditingController(text: '100');
  String? _aId;
  String? _bId;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _distance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = AppScope.of(context);
    final s = state.settings;
    final t = Theme.of(context);

    if (state.vehicles.length < 2) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.compare_arrows_rounded,
            title: 'Compare two vehicles',
            message: state.vehicles.isEmpty
                ? 'Add two vehicles, for example your petrol car and an EV you are considering, to see which is cheaper to run.'
                : 'Add one more vehicle to compare it with "${state.vehicles.first.name}". It can be an EV you are thinking of buying.',
            actionLabel: 'Add vehicle',
            onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleFormScreen())),
          ),
        ),
      );
    }

    final a = state.vehicleById(_aId) ?? state.vehicles[0];
    var b = state.vehicleById(_bId) ?? state.vehicles.firstWhere((v) => v.id != a.id, orElse: () => state.vehicles[1]);
    if (b.id == a.id) b = state.vehicles.firstWhere((v) => v.id != a.id);

    final km = s.distanceUnit.toKm(parseNum(_distance.text));
    TripEstimate est(Vehicle v) =>
        TripCalculator.estimate(vehicle: v, oneWayKm: km, chargingLossPercent: s.chargingLossPercent);
    final ea = est(a);
    final eb = est(b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        VehiclePicker(label: 'Vehicle A', selected: a, onChanged: (v) => setState(() => _aId = v.id)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Center(
            child: IconButton.filledTonal(
              tooltip: 'Swap vehicles',
              onPressed: () => setState(() {
                _aId = b.id;
                _bId = a.id;
              }),
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
        ),
        VehiclePicker(label: 'Vehicle B', selected: b, onChanged: (v) => setState(() => _bId = v.id)),
        const SizedBox(height: 16),
        NumberField(
          controller: _distance,
          label: 'Distance to compare',
          unit: const DistanceUnitMenu(),
          icon: Icons.straighten_rounded,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        if (km > 0 && ea.isValid && eb.isValid)
          _ComparisonResult(a: a, b: b, ea: ea, eb: eb, settings: s)
        else
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              km <= 0 ? 'Enter a distance to compare.' : 'One of these vehicles is missing a price or mileage. Edit it in the Garage.',
              textAlign: TextAlign.center,
              style: t.textTheme.bodyLarge,
            ),
          ),
        const EstimateNote(),
      ],
    );
  }
}

class _ComparisonResult extends StatelessWidget {
  const _ComparisonResult({required this.a, required this.b, required this.ea, required this.eb, required this.settings});

  final Vehicle a;
  final Vehicle b;
  final TripEstimate ea;
  final TripEstimate eb;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = settings;
    final diff = (ea.totalCost - eb.totalCost).abs();
    final cheaper = ea.totalCost <= eb.totalCost ? a : b;
    final dearer = identical(cheaper, a) ? eb : ea;
    final pct = dearer.totalCost > 0 ? diff / dearer.totalCost * 100 : 0.0;
    final same = diff < 0.005;
    final maxCost = ea.totalCost > eb.totalCost ? ea.totalCost : eb.totalCost;

    // Savings per 1,000 distance units, a familiar yardstick.
    final per1000 = (ea.costPerKm - eb.costPerKm).abs() * s.distanceUnit.toKm(1000);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.saving.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.savings_rounded, color: AppColors.saving, size: 36),
              const SizedBox(width: 16),
              Expanded(
                child: same
                    ? Text('Both cost the same for this distance.', style: t.textTheme.titleMedium)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${cheaper.name} is cheaper',
                            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Saves ${s.cost(diff)} (${num0(pct)}%) on this trip and about '
                            '${s.cost(per1000)} every 1,000 ${s.distanceUnit.short}.',
                            style: t.textTheme.bodyMedium?.copyWith(height: 1.35),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _Bar(vehicle: a, estimate: ea, max: maxCost, settings: s, best: !same && identical(cheaper, a)),
                const Divider(height: 28),
                _Bar(vehicle: b, estimate: eb, max: maxCost, settings: s, best: !same && identical(cheaper, b)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.vehicle, required this.estimate, required this.max, required this.settings, required this.best});

  final Vehicle vehicle;
  final TripEstimate estimate;
  final double max;
  final AppSettings settings;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = energyColor(vehicle.isElectric);
    final frac = max > 0 ? (estimate.totalCost / max).clamp(0.04, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            VehicleAvatar(vehicle: vehicle, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vehicle.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    '${settings.energy(estimate)} · ${settings.costPerDistance(estimate.costPerKm)}',
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                  if (best) ...[
                    const SizedBox(height: 6),
                    const Pill(label: 'Cheaper', color: AppColors.saving, icon: Icons.check_rounded),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(settings.cost(estimate.totalCost),
                style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Container(height: 12, color: c.withValues(alpha: 0.12)),
              FractionallySizedBox(widthFactor: frac, child: Container(height: 12, color: c)),
            ],
          ),
        ),
      ],
    );
  }
}
