import 'package:flutter/material.dart';

import '../core/display.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/vehicle.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'vehicle_form_screen.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  void _add(BuildContext context) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleFormScreen()));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    if (state.vehicles.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.garage_rounded,
            title: 'Your garage is empty',
            message: 'Add fuel or electric vehicles. You can save as many as you like.',
            actionLabel: 'Add vehicle',
            onAction: () => _add(context),
          ),
        ),
      );
    }

    final defaultId = state.defaultVehicle?.id;
    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: state.vehicles.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final v = state.vehicles[i];
            return _VehicleCard(vehicle: v, isDefault: v.id == defaultId);
          },
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'add-vehicle',
            onPressed: () => _add(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add vehicle'),
          ),
        ),
      ],
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.isDefault});
  final Vehicle vehicle;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final state = AppScope.of(context);
    final s = state.settings;
    final v = vehicle;
    final c = energyColor(v.isElectric);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: v)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  VehicleAvatar(vehicle: v, size: 50),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Pill(label: v.isElectric ? 'Electric' : v.fuelKind.label.split(' ').first, color: c, icon: v.energy.icon),
                            if (isDefault)
                              Pill(label: 'Default', color: t.colorScheme.primary, icon: Icons.star_rounded),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    onSelected: (val) async {
                      if (val == 'default') {
                        await state.setDefaultVehicle(v.id);
                      } else if (val == 'edit' && context.mounted) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: v)));
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      if (!isDefault) const PopupMenuItem(value: 'default', child: Text('Set as default')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Spec(label: v.isElectric ? 'Efficiency' : 'Mileage', value: s.efficiency(v)),
                  _Spec(label: v.isElectric ? 'Home rate' : 'Fuel price', value: s.unitPrice(v)),
                  if (v.isElectric && v.rangeKm > 0) _Spec(label: 'Full range', value: '~${s.distance(v.rangeKm)}'),
                  if (v.isElectric && v.rangeKm <= 0 && v.hasPublicPrice)
                    _Spec(label: 'Public rate', value: '${money(s.currencySymbol, v.publicPricePerKwh)}/kWh'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
