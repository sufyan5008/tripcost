import 'package:flutter/material.dart';

import '../core/units.dart';
import '../state/app_state.dart';
import 'common.dart';

/// Unit pickers used inside input fields. Each one changes the same app-wide
/// setting as the Settings screen, so the choice applies everywhere.
/// [onChanged] fires after the setting is saved, with the previous unit.

class DistanceUnitMenu extends StatelessWidget {
  const DistanceUnitMenu({super.key, this.onChanged});
  final void Function(DistanceUnit from, DistanceUnit to)? onChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    return UnitMenu<DistanceUnit>(
      value: s.distanceUnit,
      options: DistanceUnit.values,
      short: (u) => u.short,
      label: (u) => u.label,
      onSelected: (u) async {
        final from = s.distanceUnit;
        await state.updateSettings(s.copyWith(distanceUnit: u));
        onChanged?.call(from, u);
      },
    );
  }
}

class VolumeUnitMenu extends StatelessWidget {
  const VolumeUnitMenu({super.key, this.onChanged});
  final void Function(VolumeUnit from, VolumeUnit to)? onChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    return UnitMenu<VolumeUnit>(
      value: s.volumeUnit,
      options: VolumeUnit.values,
      prefix: 'per ',
      short: (u) => u == VolumeUnit.litre ? 'L' : (u == VolumeUnit.usGallon ? 'US gal' : 'UK gal'),
      label: (u) => u.label,
      onSelected: (u) async {
        final from = s.volumeUnit;
        await state.updateSettings(s.copyWith(volumeUnit: u));
        onChanged?.call(from, u);
      },
    );
  }
}

class FuelEconomyUnitMenu extends StatelessWidget {
  const FuelEconomyUnitMenu({super.key, this.onChanged});
  final void Function(FuelEconomyUnit from, FuelEconomyUnit to)? onChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    return UnitMenu<FuelEconomyUnit>(
      value: s.fuelEconomyUnit,
      options: FuelEconomyUnit.values,
      short: (u) => u.short,
      label: (u) => '${u.short} · ${u.label}',
      onSelected: (u) async {
        final from = s.fuelEconomyUnit;
        await state.updateSettings(s.copyWith(fuelEconomyUnit: u));
        onChanged?.call(from, u);
      },
    );
  }
}

class EvEconomyUnitMenu extends StatelessWidget {
  const EvEconomyUnitMenu({super.key, this.onChanged});
  final void Function(EvEconomyUnit from, EvEconomyUnit to)? onChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    return UnitMenu<EvEconomyUnit>(
      value: s.evEconomyUnit,
      options: EvEconomyUnit.values,
      short: (u) => u.short,
      label: (u) => '${u.short} · ${u.label}',
      onSelected: (u) async {
        final from = s.evEconomyUnit;
        await state.updateSettings(s.copyWith(evEconomyUnit: u));
        onChanged?.call(from, u);
      },
    );
  }
}
