import 'package:flutter/material.dart';

import '../core/display.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/saved_trip.dart';
import '../models/vehicle.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _clearAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all saved trips?'),
        content: const Text('This removes every saved trip from this device. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) await AppScope.read(context).clearTrips();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final trips = state.trips;
    final s = state.settings;
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved trips'),
        actions: [
          if (trips.isNotEmpty)
            IconButton(
              tooltip: 'Clear all',
              onPressed: () => _clearAll(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: trips.isEmpty
          ? const Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'No saved trips yet',
                  message: 'Tap "Save trip" on any estimate to keep it here for later.',
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                  child: Text(
                    '${trips.length} saved · swipe a trip to delete it',
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ),
                for (var i = 0; i < trips.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey(trips[i].id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(color: t.colorScheme.errorContainer, borderRadius: BorderRadius.circular(20)),
                        child: Icon(Icons.delete_outline_rounded, color: t.colorScheme.onErrorContainer),
                      ),
                      onDismissed: (_) {
                        final trip = trips[i];
                        final index = i;
                        final st = AppScope.read(context);
                        st.deleteTrip(trip.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: const Text('Trip deleted'),
                            action: SnackBarAction(label: 'Undo', onPressed: () => st.restoreTrip(trip, index)),
                          ));
                      },
                      child: _TripCard(trip: trips[i], distance: s.distance),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.distance});
  final SavedTrip trip;
  final String Function(double) distance;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final electric = trip.energy == EnergyType.electric;
    final c = energyColor(electric);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: c.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(14)),
              child: Icon(electric ? Icons.bolt_rounded : Icons.local_gas_station_rounded, color: c),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '${trip.vehicleName} · ${distance(trip.distanceKm)}${trip.roundTrip ? ' (return)' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                  Text(
                    shortDate(trip.createdAt),
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(money(trip.currencySymbol, trip.totalCost),
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                if (trip.people > 1)
                  Text(
                    '${money(trip.currencySymbol, trip.perPerson)} × ${trip.people}',
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
