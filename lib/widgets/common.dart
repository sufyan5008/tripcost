import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/vehicle.dart';

/// A labelled numeric input with a unit suffix.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.unit,
    this.prefix,
    this.hint,
    this.helper,
    this.icon,
    this.onChanged,
    this.validator,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;

  /// Tappable unit selector shown at the end of the field (overrides [suffix]).
  final Widget? unit;
  final String? prefix;
  final String? hint;
  final String? helper;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: decimalFormatters,
      textInputAction: textInputAction,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperMaxLines: 2,
        prefixIcon: icon == null ? null : Icon(icon),
        prefixText: prefix == null ? null : '$prefix ',
        suffixText: unit == null ? suffix : null,
        suffixIcon: unit == null ? null : Padding(padding: const EdgeInsets.only(right: 6), child: unit),
        suffixIconConstraints: const BoxConstraints(minHeight: 40),
      ),
    );
  }
}

/// Validator: required positive number.
String? positiveNumber(String? v, {String what = 'a value'}) {
  if (parseNum(v ?? '') <= 0) return 'Enter $what greater than 0';
  return null;
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: t.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: t.colorScheme.onSurfaceVariant,
                letterSpacing: 0.2,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Rounded icon badge in the vehicle's energy colour.
class VehicleAvatar extends StatelessWidget {
  const VehicleAvatar({super.key, required this.vehicle, this.size = 44});
  final Vehicle vehicle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = energyColor(vehicle.isElectric);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(size * 0.32)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(vehicle.body.icon, color: c, size: size * 0.52),
          Positioned(
            right: size * 0.06,
            bottom: size * 0.06,
            child: Icon(vehicle.energy.icon, color: c, size: size * 0.26),
          ),
        ],
      ),
    );
  }
}

/// Small coloured pill, e.g. "Electric".
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

/// A compact statistic: label above value.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, required this.icon, this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = color ?? t.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c),
          const SizedBox(height: 10),
          Text(label, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

/// Two-column grid of [StatTile]s.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(Row(
        children: [
          Expanded(child: children[i]),
          const SizedBox(width: 10),
          Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
        ],
      ));
      if (i + 2 < children.length) rows.add(const SizedBox(height: 10));
    }
    return Column(children: rows);
  }
}

/// +/- stepper for small integers (passengers, days).
class Stepper2 extends StatelessWidget {
  const Stepper2({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 20,
    this.icon,
    this.caption,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final IconData? icon;
  final String? caption;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: t.inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, color: t.colorScheme.onSurfaceVariant), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: t.textTheme.bodyLarge),
                if (caption != null)
                  Text(caption!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Decrease',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Increase',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

/// Friendly empty state with a call to action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: t.colorScheme.primaryContainer, shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: t.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.center, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.4),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(200, 52)),
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Estimates only" note shown beneath results.
class EstimateNote extends StatelessWidget {
  const EstimateNote({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: t.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Estimates only. Real costs vary with traffic, speed, load, weather and driving style.',
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact dropdown for picking a unit right inside an input field.
/// Shows e.g. "km ▾"; picking an option calls [onSelected].
class UnitMenu<T> extends StatelessWidget {
  const UnitMenu({
    super.key,
    required this.value,
    required this.options,
    required this.short,
    required this.onSelected,
    this.label,
    this.prefix = '',
  });

  final T value;
  final List<T> options;
  final String Function(T) short;

  /// Longer description shown in the menu (defaults to [short]).
  final String Function(T)? label;

  /// Text before the unit, e.g. "per ".
  final String prefix;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return PopupMenuButton<T>(
      tooltip: 'Change unit',
      initialValue: value,
      onSelected: (v) {
        if (v != value) onSelected(v);
      },
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (_) => [
        for (final o in options)
          PopupMenuItem<T>(
            value: o,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: o == value ? Icon(Icons.check_rounded, size: 20, color: t.colorScheme.primary) : null,
                ),
                Flexible(child: Text(label?.call(o) ?? short(o))),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
        decoration: BoxDecoration(
          color: t.colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$prefix${short(value)}',
              style: TextStyle(color: t.colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 14),
            ),
            Icon(Icons.arrow_drop_down_rounded, color: t.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
