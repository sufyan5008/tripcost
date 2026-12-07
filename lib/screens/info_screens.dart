import 'package:flutter/material.dart';

/// Keep this text identical to docs/privacy-policy.html (the public URL
/// you give Google Play).
const String kPrivacyUpdated = '22 November 2026';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DocScreen(
      title: 'Privacy policy',
      intro: 'Last updated $kPrivacyUpdated',
      sections: [
        ('Summary', 'TripTally does not collect, share or sell any personal data. Everything you enter stays on your device.'),
        (
          'Data stored on your device',
          'Your vehicles (name, type, mileage or efficiency, battery size, prices), saved trips and app settings '
              'are stored only in the app\'s private storage on your phone. They are never uploaded to any server.'
        ),
        (
          'No internet, accounts, ads or tracking',
          'The app does not request internet access, does not require an account, contains no advertising, '
              'and uses no analytics, crash reporting or tracking tools.'
        ),
        (
          'Permissions',
          'TripTally does not request any special Android permissions: no location, contacts, camera, storage, '
              'microphone or phone access.'
        ),
        (
          'Sharing',
          'When you tap "Share", Android\'s share menu opens with a text summary of your estimate. Nothing is sent '
              'unless you choose an app and send it yourself.'
        ),
        (
          'Deleting your data',
          'Use Settings → Delete all data to erase everything, or uninstall the app. Android backup may keep '
              'a copy in your own Google account if you have device backup turned on.'
        ),
        ('Children', 'The app is a general-audience utility and is not directed at children.'),
        (
          'Changes',
          'If this policy changes, the updated version will be published at the same address with a new date.'
        ),
        ('Contact', 'Questions? Use the developer contact email on the app\'s Google Play page.'),
      ],
    );
  }
}

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DocScreen(
      title: 'How estimates work',
      intro: 'TripTally uses simple, transparent formulas.',
      sections: [
        ('Fuel vehicles', 'Fuel needed = distance ÷ mileage\nCost = fuel needed × fuel price'),
        (
          'Electric vehicles',
          'Battery energy = distance ÷ efficiency\n'
              'Energy from the charger = battery energy ÷ (1 − charging loss)\n'
              'Cost = energy from the charger × price per kWh'
        ),
        (
          'Battery used & charging stops',
          'Battery used compares the trip\'s energy with your usable battery size. Charging stops assume you start '
              'at 100%, keep a 10% reserve and charge from 10% to 80% at each stop. Treat this as a rough guide and '
              'always plan real routes with your car\'s navigation.'
        ),
        ('Splitting', 'The total is divided equally between everyone sharing the trip.'),
        (
          'Monthly budget',
          'Daily cost × driving days per week × 52 weeks ÷ 12 months.'
        ),
        (
          'Accuracy',
          'Real consumption depends on speed, traffic, terrain, load, tyre pressure, weather, air-conditioning and '
              'driving style. For the best results, use mileage you have measured yourself.'
        ),
      ],
    );
  }
}

class _DocScreen extends StatelessWidget {
  const _DocScreen({required this.title, required this.intro, required this.sections});

  final String title;
  final String intro;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Text(intro, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          for (final (h, body) in sections) ...[
            const SizedBox(height: 18),
            Text(h, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(body, style: t.textTheme.bodyLarge?.copyWith(height: 1.5)),
          ],
        ],
      ),
    );
  }
}
