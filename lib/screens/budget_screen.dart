import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/display.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/unit_menus.dart';
import '../widgets/vehicle_picker.dart';
import 'vehicle_form_screen.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> with AutomaticKeepAliveClientMixin {
  final _perDay = TextEditingController(text: '30');
  int _days = 5;
  String? _vehicleId;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _perDay.dispose();
    super.dispose();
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
            icon: Icons.calendar_month_rounded,
            title: 'Plan your monthly spend',
            message: 'Add a vehicle to see what your daily commute costs per week, month and year.',
            actionLabel: 'Add vehicle',
            onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleFormScreen())),
          ),
        ),
      );
    }

    final v = state.vehicleById(_vehicleId) ?? state.defaultVehicle!;
    final km = s.distanceUnit.toKm(parseNum(_perDay.text));
    final c = TripCalculator.commute(
      vehicle: v,
      kmPerDay: km,
      daysPerWeek: _days,
      chargingLossPercent: s.chargingLossPercent,
    );
    final valid = km > 0 && c.perDay > 0;
    final accent = energyColor(v.isElectric);

    final others = state.vehicles.where((o) => o.id != v.id).map((o) {
      final oc = TripCalculator.commute(
        vehicle: o,
        kmPerDay: km,
        daysPerWeek: _days,
        chargingLossPercent: s.chargingLossPercent,
      );
      return (vehicle: o, monthly: oc.perMonth);
    }).toList()
      ..sort((x, y) => x.monthly.compareTo(y.monthly));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        VehiclePicker(selected: v, onChanged: (nv) => setState(() => _vehicleId = nv.id)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                NumberField(
                  controller: _perDay,
                  label: 'Distance per day',
                  helper: 'Total for the day, including the return journey.',
                  unit: const DistanceUnitMenu(),
                  icon: Icons.straighten_rounded,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                Stepper2(
                  label: 'Driving days',
                  caption: 'Per week',
                  icon: Icons.event_repeat_rounded,
                  value: _days,
                  max: 7,
                  onChanged: (d) => setState(() => _days = d),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!valid)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Enter your daily distance to see your budget.',
                textAlign: TextAlign.center, style: t.textTheme.bodyLarge),
          )
        else ...[
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  color: accent.withValues(alpha: 0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Every month', style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(s.cost(c.perMonth),
                            style: t.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        v.isElectric
                            ? '≈ ${num0(c.energyPerMonth)} kWh of electricity'
                            : '≈ ${s.fuelVolume(c.energyPerMonth)} of fuel',
                        style: t.textTheme.bodyMedium?.copyWith(color: accent, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: StatGrid(children: [
                    StatTile(label: 'Per day', value: s.cost(c.perDay), icon: Icons.today_rounded),
                    StatTile(label: 'Per week', value: s.cost(c.perWeek), icon: Icons.view_week_rounded),
                    StatTile(label: 'Per year', value: s.cost(c.perYear), icon: Icons.calendar_today_rounded),
                    StatTile(
                      label: 'Distance / month',
                      value: s.distance(km * _days * CommuteCost.weeksPerMonth),
                      icon: Icons.route_rounded,
                    ),
                  ]),
                ),
              ],
            ),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionTitle('Same driving in your other vehicles'),
            Card(
              child: Column(
                children: [
                  for (final o in others)
                    ListTile(
                      leading: VehicleAvatar(vehicle: o.vehicle, size: 40),
                      title: Text(o.vehicle.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(_deltaText(o.monthly - c.perMonth, s.cost)),
                      trailing: Text('${s.cost(o.monthly)}/mo', style: const TextStyle(fontWeight: FontWeight.w700)),
                      onTap: () => setState(() => _vehicleId = o.vehicle.id),
                    ),
                ],
              ),
            ),
          ],
        ],
        const EstimateNote(),
      ],
    );
  }

  String _deltaText(double d, String Function(double) fmt) {
    if (d.abs() < 0.005) return 'Same cost';
    return d < 0 ? '${fmt(-d)} cheaper per month' : '${fmt(d)} more per month';
  }
}
