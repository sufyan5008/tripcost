import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../screens/vehicle_form_screen.dart';
import '../state/app_state.dart';
import 'common.dart';

/// Tappable card that shows the chosen vehicle and opens a picker sheet.
class VehiclePicker extends StatelessWidget {
  const VehiclePicker({super.key, required this.selected, required this.onChanged, this.label});

  final Vehicle? selected;
  final ValueChanged<Vehicle> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final v = selected;
    return Material(
      color: t.inputDecorationTheme.fillColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final picked = await pickVehicle(context, selectedId: v?.id);
          if (picked != null) onChanged(picked);
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (v != null)
                VehicleAvatar(vehicle: v)
              else
                CircleAvatar(radius: 22, child: Icon(Icons.add_rounded, color: t.colorScheme.primary)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label ?? 'Vehicle',
                      style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      v?.name ?? 'Choose a vehicle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (v != null)
                      Text(v.subtitle, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.unfold_more_rounded, color: t.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

Future<Vehicle?> pickVehicle(BuildContext context, {String? selectedId}) {
  return showModalBottomSheet<Vehicle>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final state = AppScope.of(ctx);
      final t = Theme.of(ctx);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Choose vehicle', style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final v in state.vehicles)
                      ListTile(
                        leading: VehicleAvatar(vehicle: v, size: 40),
                        title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(v.subtitle),
                        trailing: v.id == selectedId
                            ? Icon(Icons.check_circle_rounded, color: t.colorScheme.primary)
                            : null,
                        onTap: () => Navigator.pop(ctx, v),
                      ),
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.colorScheme.primaryContainer,
                        child: Icon(Icons.add_rounded, color: t.colorScheme.onPrimaryContainer),
                      ),
                      title: const Text('Add a new vehicle', style: TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () async {
                        final created = await Navigator.push<Vehicle>(
                          ctx,
                          MaterialPageRoute(builder: (_) => const VehicleFormScreen()),
                        );
                        if (created != null && ctx.mounted) Navigator.pop(ctx, created);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
