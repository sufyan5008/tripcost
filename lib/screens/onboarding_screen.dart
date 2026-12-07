import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../models/vehicle.dart';
import '../state/app_state.dart';
import 'vehicle_form_screen.dart';

/// Brand gradient shared with the app icon.
const _brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0A5F8C), Color(0xFF0B8378), Color(0xFF14A85A)],
  stops: [0, 0.55, 1],
);

/// First-run welcome: explains the app, then asks what the user drives.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  Future<void> _choose(EnergyType? type) async {
    final state = AppScope.read(context);
    if (type != null) {
      final created = await Navigator.push<Vehicle>(
        context,
        MaterialPageRoute(builder: (_) => VehicleFormScreen(initialEnergy: type)),
      );
      if (created == null) return; // User backed out; stay here.
    }
    await state.completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: PopScope(
        canPop: _step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _step == 1) setState(() => _step = 0);
        },
        child: Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(anim),
                child: child,
              ),
            ),
            child: _step == 0
                ? _Welcome(key: const ValueKey('welcome'), onNext: () => setState(() => _step = 1))
                : _ChooseType(
                    key: const ValueKey('choose'),
                    onChoose: _choose,
                    onBack: () => setState(() => _step = 0),
                  ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 1: welcome
// ---------------------------------------------------------------------------

class _Welcome extends StatelessWidget {
  const _Welcome({super.key, required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return _OnboardingLayout(
      step: 0,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 8)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Image.asset('assets/app_icon.png', width: 64, height: 64, semanticLabel: 'TripTally logo'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TripTally',
                        style: t.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    Text('Fuel & EV calculator',
                        style: t.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Text(
            'Know your trip cost\nbefore you go.',
            style: t.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.18,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Plan, split and compare trips for petrol, diesel and electric vehicles.',
            style: t.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.86), height: 1.4),
          ),
        ],
      ),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FeatureRow(
            index: 0,
            color: AppColors.brand,
            icon: Icons.calculate_rounded,
            title: 'Instant trip estimates',
            text: 'Fuel or energy needed and the total cost, as you type.',
          ),
          _FeatureRow(
            index: 1,
            color: Color(0xFF7C4DFF),
            icon: Icons.groups_rounded,
            title: 'Split with friends',
            text: 'See what each person pays and share it in one tap.',
          ),
          _FeatureRow(
            index: 2,
            color: AppColors.electric,
            icon: Icons.compare_arrows_rounded,
            title: 'Fuel vs. electric',
            text: 'Compare any two vehicles and plan a monthly budget.',
          ),
          _FeatureRow(
            index: 3,
            color: AppColors.fuel,
            icon: Icons.verified_user_rounded,
            title: 'Private by design',
            text: 'No account, no ads, no internet. Data stays on your phone.',
          ),
        ],
      ),
      footer: _GradientButton(label: 'Get started', onPressed: onNext),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.index,
    required this.color,
    required this.icon,
    required this.title,
    required this.text,
  });

  final int index;
  final Color color;
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final isDark = t.brightness == Brightness.dark;
    return _StaggeredIn(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? t.colorScheme.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.25 : 0.55)),
            boxShadow: isDark
                ? null
                : [BoxShadow(color: const Color(0xFF0B3B52).withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0.10)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: choose vehicle type
// ---------------------------------------------------------------------------

class _ChooseType extends StatelessWidget {
  const _ChooseType({super.key, required this.onChoose, required this.onBack});
  final ValueChanged<EnergyType?> onChoose;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return _OnboardingLayout(
      step: 1,
      onBack: onBack,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What do you drive?',
            style: t.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Add your first vehicle with its mileage and price. It takes less than a minute.',
            style: t.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.86), height: 1.4),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredIn(
            index: 0,
            child: _TypeCard(
              color: AppColors.fuel,
              icon: Icons.local_gas_station_rounded,
              title: 'Fuel vehicle',
              text: 'Car, motorcycle, rickshaw or van',
              tags: const ['Petrol', 'Diesel', 'LPG'],
              onTap: () => onChoose(EnergyType.fuel),
            ),
          ),
          const SizedBox(height: 14),
          _StaggeredIn(
            index: 1,
            child: _TypeCard(
              color: AppColors.electric,
              icon: Icons.bolt_rounded,
              title: 'Electric vehicle',
              text: 'EV car, e-scooter or e-bike',
              tags: const ['Home & public charging'],
              onTap: () => onChoose(EnergyType.electric),
            ),
          ),
          const SizedBox(height: 20),
          _StaggeredIn(
            index: 2,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: t.colorScheme.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Have both? Add one now and the other later from your Garage.',
                      style: t.textTheme.bodyMedium?.copyWith(height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        onPressed: () => onChoose(null),
        child: const Text('Skip for now'),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.text,
    required this.tags,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String text;
  final List<String> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final isDark = t.brightness == Brightness.dark;
    return Material(
      color: isDark ? t.colorScheme.surfaceContainerHigh : Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withValues(alpha: isDark ? 0.45 : 0.35), width: 1.4),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, Color.lerp(color, Colors.black, 0.18)!],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(text, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in tags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.arrow_forward_rounded, color: color, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared layout pieces
// ---------------------------------------------------------------------------

/// Gradient header with a rounded content sheet overlapping it, step dots
/// and a pinned footer action.
class _OnboardingLayout extends StatelessWidget {
  const _OnboardingLayout({
    required this.step,
    required this.header,
    required this.body,
    required this.footer,
    this.onBack,
  });

  final int step;
  final Widget header;
  final Widget body;
  final Widget footer;
  final VoidCallback? onBack;

  static const double _overlap = 28;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  decoration: const BoxDecoration(gradient: _brandGradient),
                  child: Stack(
                    children: [
                      const Positioned.fill(child: CustomPaint(painter: _HeaderDecorPainter())),
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, top + 12, 24, 28 + _overlap),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 44,
                              child: Row(
                                children: [
                                  if (onBack != null)
                                    IconButton(
                                      tooltip: 'Back',
                                      onPressed: onBack,
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.arrow_back_rounded),
                                    ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Step ${step + 1} of 2',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            header,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Sheet
                Transform.translate(
                  offset: const Offset(0, -_overlap),
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: body,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Footer
        Container(
          padding: EdgeInsets.fromLTRB(24, 10, 24, bottom + 14),
          color: t.scaffoldBackgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepDots(step: step),
              const SizedBox(height: 14),
              footer,
            ],
          ),
        ),
      ],
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 2; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == step ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              gradient: i == step ? _brandGradient : null,
              color: i == step ? null : t.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}

/// Fades and slides a child in, staggered by [index].
class _StaggeredIn extends StatelessWidget {
  const _StaggeredIn({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = 0.12 * index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + 120 * index),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) {
        final p = ((v - delay) / (1 - delay)).clamp(0.0, 1.0);
        return Opacity(
          opacity: p,
          child: Transform.translate(offset: Offset(0, 18 * (1 - p)), child: child),
        );
      },
      child: child,
    );
  }
}

/// Soft circles plus a dashed route ending in a pin, echoing the app icon.
class _HeaderDecorPainter extends CustomPainter {
  const _HeaderDecorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final circle = Paint()..color = Colors.white.withValues(alpha: 0.07);
    canvas.drawCircle(Offset(w * 1.02, h * 0.08), w * 0.42, circle);
    canvas.drawCircle(Offset(w * 0.86, h * 0.92), w * 0.22, circle);
    canvas.drawCircle(Offset(-w * 0.1, h * 0.75), w * 0.25, Paint()..color = Colors.white.withValues(alpha: 0.05));

    // Dashed route; its end stays clear of the "Step x of 2" badge.
    final endY = math.max(h * 0.38, 150.0);
    final path = Path()
      ..moveTo(w * 0.52, h * 0.95)
      ..cubicTo(w * 0.72, h * 0.92, w * 0.62, h * 0.62, w * 0.80, h * 0.52)
      ..cubicTo(w * 0.92, h * 0.46, w * 0.80, endY + 10, w * 0.88, endY);
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 14) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 7, metric.length)), dash);
      }
    }

    // Pin at the end of the route
    final pin = Offset(w * 0.88, endY - 22);
    const r = 11.0;
    final pinPaint = Paint()..color = Colors.white.withValues(alpha: 0.22);
    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: pin, radius: r))
      ..addOval(Rect.fromCircle(center: pin, radius: r * 0.42))
      ..moveTo(pin.dx - r * 0.8, pin.dy + r * 0.55)
      ..lineTo(pin.dx, pin.dy + r * 1.9)
      ..lineTo(pin.dx + r * 0.8, pin.dy + r * 0.55)
      ..close();
    canvas.drawPath(pinPath..fillType = PathFillType.evenOdd, pinPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Primary call-to-action in the brand gradient (same in light and dark).
class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0B8378).withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: _brandGradient),
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
