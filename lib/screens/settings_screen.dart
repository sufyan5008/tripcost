import 'package:flutter/material.dart';

import '../core/currencies.dart';
import '../core/format.dart';
import '../core/units.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'info_screens.dart';

const String kAppVersion = '1.0.0';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SectionTitle('Currency & units'),
          Card(
            child: Column(
              children: [
                _Row(
                  icon: Icons.payments_outlined,
                  title: 'Currency',
                  value: '${s.currencyCode} (${s.currencySymbol})',
                  onTap: () async {
                    final c = await _pickCurrency(context, s.currencyCode);
                    if (c != null) await state.updateSettings(s.copyWith(currencyCode: c.code, currencySymbol: c.symbol));
                  },
                ),
                _Row(
                  icon: Icons.straighten_rounded,
                  title: 'Distance',
                  value: s.distanceUnit.label,
                  onTap: () async {
                    final u = await _pickOption(context, 'Distance', DistanceUnit.values, s.distanceUnit, (u) => u.label);
                    if (u != null) await state.updateSettings(s.copyWith(distanceUnit: u));
                  },
                ),
                _Row(
                  icon: Icons.water_drop_outlined,
                  title: 'Fuel volume',
                  value: s.volumeUnit.label,
                  onTap: () async {
                    final u = await _pickOption(context, 'Fuel volume', VolumeUnit.values, s.volumeUnit, (u) => u.label);
                    if (u != null) await state.updateSettings(s.copyWith(volumeUnit: u));
                  },
                ),
                _Row(
                  icon: Icons.local_gas_station_outlined,
                  title: 'Fuel mileage',
                  value: s.fuelEconomyUnit.short,
                  onTap: () async {
                    final u = await _pickOption(
                        context, 'Fuel mileage', FuelEconomyUnit.values, s.fuelEconomyUnit, (u) => '${u.label} (${u.short})');
                    if (u != null) await state.updateSettings(s.copyWith(fuelEconomyUnit: u));
                  },
                ),
                _Row(
                  icon: Icons.bolt_outlined,
                  title: 'EV efficiency',
                  value: s.evEconomyUnit.short,
                  onTap: () async {
                    final u = await _pickOption(
                        context, 'EV efficiency', EvEconomyUnit.values, s.evEconomyUnit, (u) => '${u.label} (${u.short})');
                    if (u != null) await state.updateSettings(s.copyWith(evEconomyUnit: u));
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Text(
              'Saved vehicles are converted automatically when you change units.',
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Electric vehicles'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Charging loss', style: TextStyle(fontSize: 16))),
                      Text('${num0(s.chargingLossPercent)}%', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Energy lost as heat while charging. 8–12% is typical at home, so 10% is a safe default.',
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                  Slider(
                    value: s.chargingLossPercent.clamp(0, 25),
                    min: 0,
                    max: 25,
                    divisions: 25,
                    label: '${num0(s.chargingLossPercent)}%',
                    onChanged: (v) => state.updateSettings(s.copyWith(chargingLossPercent: v)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (m) => state.updateSettings(s.copyWith(themeMode: m.first)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle('About'),
          Card(
            child: Column(
              children: [
                _Row(
                  icon: Icons.functions_rounded,
                  title: 'How estimates work',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HowItWorksScreen())),
                ),
                _Row(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy policy',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())),
                ),
                // Required: the BSD/MIT/Apache licences of Flutter and the
                // packages bundled in the app must be shown to users.
                _Row(
                  icon: Icons.gavel_rounded,
                  title: 'Open-source licences',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'TripTally',
                    applicationVersion: kAppVersion,
                  ),
                ),
                const _Row(icon: Icons.info_outline_rounded, title: 'Version', value: kAppVersion),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Your data'),
          Card(
            child: _Row(
              icon: Icons.delete_forever_outlined,
              title: 'Delete all data',
              subtitle: 'Removes vehicles, trips and settings from this device',
              danger: true,
              onTap: () => _confirmDeleteAll(context),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text(
          'Every vehicle, saved trip and setting will be erased from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final state = AppScope.read(context);
      Navigator.of(context).popUntil((r) => r.isFirst);
      await state.deleteAllData();
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.value, this.subtitle, this.onTap, this.danger = false});

  final IconData icon;
  final String title;
  final String? value;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final color = danger ? t.colorScheme.error : null;
    return ListTile(
      leading: Icon(icon, color: color ?? t.colorScheme.onSurfaceVariant),
      title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(value!, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: t.colorScheme.onSurfaceVariant),
          ],
        ],
      ),
      onTap: onTap,
    );
  }
}

Future<T?> _pickOption<T>(BuildContext context, String title, List<T> options, T current, String Function(T) label) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final t = Theme.of(ctx);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(title, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
            for (final o in options)
              ListTile(
                title: Text(label(o)),
                trailing: o == current ? Icon(Icons.check_circle_rounded, color: t.colorScheme.primary) : null,
                onTap: () => Navigator.pop(ctx, o),
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

Future<Currency?> _pickCurrency(BuildContext context, String currentCode) {
  return showModalBottomSheet<Currency>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => _CurrencySheet(currentCode: currentCode),
  );
}

class _CurrencySheet extends StatefulWidget {
  const _CurrencySheet({required this.currentCode});
  final String currentCode;

  @override
  State<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends State<_CurrencySheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final q = _q.toLowerCase();
    final list = kCurrencies
        .where((c) => q.isEmpty || c.code.toLowerCase().contains(q) || c.name.toLowerCase().contains(q))
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: false,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Search currency'),
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final c in list)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.colorScheme.secondaryContainer,
                        child: FittedBox(
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Text(c.symbol, style: TextStyle(color: t.colorScheme.onSecondaryContainer)),
                          ),
                        ),
                      ),
                      title: Text(c.name),
                      subtitle: Text(c.code),
                      trailing: c.code == widget.currentCode
                          ? Icon(Icons.check_circle_rounded, color: t.colorScheme.primary)
                          : null,
                      onTap: () => Navigator.pop(context, c),
                    ),
                  Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
