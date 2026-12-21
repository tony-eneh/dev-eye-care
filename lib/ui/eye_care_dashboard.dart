import 'package:flutter/material.dart';

import '../core/eye_care_controller.dart';
import '../core/session_phase.dart';
import '../core/time_formatters.dart';
import '../theme/motion.dart';

class EyeCareDashboard extends StatelessWidget {
  const EyeCareDashboard({super.key, required this.controller});

  final EyeCareController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final isBreak = controller.phase == SessionPhase.eyeBreak;

        return Scaffold(
          body: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.slow),
            curve: AppMotion.curve,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isBreak
                    ? const [
                        Color(0xFF081B15),
                        Color(0xFF103326),
                        Color(0xFF07111F),
                      ]
                    : const [
                        Color(0xFF07111F),
                        Color(0xFF11233C),
                        Color(0xFF1A1831),
                      ],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wideLayout = constraints.maxWidth >= 940;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: _GlassPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(context),
                              const SizedBox(height: 24),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  MotionSwitcher(
                                    child: _PhasePill(
                                      key: ValueKey<SessionPhase>(
                                        controller.phase,
                                      ),
                                      label: controller.phase.shortLabel,
                                      color: isBreak
                                          ? const Color(0xFF7AF7B4)
                                          : Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                    ),
                                  ),
                                  MotionSwitcher(
                                    child: _InfoChip(
                                      key: ValueKey<String>(
                                        controller.cadenceLabel,
                                      ),
                                      icon: Icons.blur_on_rounded,
                                      label: controller.cadenceLabel,
                                    ),
                                  ),
                                  MotionSwitcher(
                                    child: _InfoChip(
                                      key: ValueKey<String>(
                                        '${controller.nextPhaseLabel}-${controller.nextPhaseDuration}',
                                      ),
                                      icon: Icons.skip_next_rounded,
                                      label:
                                          '${controller.nextPhaseLabel} • ${formatCompactDuration(controller.nextPhaseDuration)}',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              wideLayout
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        _TimerDial(
                                          remaining: controller.remaining,
                                          progress: controller.progress,
                                          accent: isBreak
                                              ? const Color(0xFF7AF7B4)
                                              : Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                          phaseLabel: controller.phase.label,
                                        ),
                                        const SizedBox(width: 28),
                                        Expanded(
                                          child: _SummaryCard(
                                            headline: controller.phase.headline,
                                            instruction: controller.instruction,
                                            statusDetail:
                                                controller.statusDetail,
                                            notificationsAvailable: controller
                                                .notificationsAvailable,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _TimerDial(
                                          remaining: controller.remaining,
                                          progress: controller.progress,
                                          accent: isBreak
                                              ? const Color(0xFF7AF7B4)
                                              : Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                          phaseLabel: controller.phase.label,
                                        ),
                                        const SizedBox(height: 24),
                                        _SummaryCard(
                                          headline: controller.phase.headline,
                                          instruction: controller.instruction,
                                          statusDetail: controller.statusDetail,
                                          notificationsAvailable:
                                              controller.notificationsAvailable,
                                        ),
                                      ],
                                    ),
                              const SizedBox(height: 28),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _StatChip(
                                    label: 'Focus',
                                    value: formatCompactDuration(
                                      controller.focusDuration,
                                    ),
                                  ),
                                  _StatChip(
                                    label: 'Break',
                                    value: formatCompactDuration(
                                      controller.breakDuration,
                                    ),
                                  ),
                                  _StatChip(
                                    label: 'Status',
                                    value: controller.isRunning
                                        ? 'Running'
                                        : 'Paused',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                children: [
                                  PressScale(
                                    child: FilledButton.icon(
                                      onPressed: controller.toggleRunning,
                                      icon: MotionSwitcher(
                                        duration: AppMotion.fast,
                                        slide: false,
                                        alignment: Alignment.center,
                                        child: Icon(
                                          controller.isRunning
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          key: ValueKey<bool>(
                                            controller.isRunning,
                                          ),
                                        ),
                                      ),
                                      label: MotionSwitcher(
                                        duration: AppMotion.fast,
                                        slide: false,
                                        child: Text(
                                          controller.isRunning
                                              ? 'Pause timer'
                                              : 'Start ${controller.phase.shortLabel.toLowerCase()}',
                                          key: ValueKey<String>(
                                            '${controller.isRunning}-${controller.phase}',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  PressScale(
                                    child: OutlinedButton.icon(
                                      onPressed: controller.skip,
                                      icon: const Icon(Icons.skip_next_rounded),
                                      label: const Text('Skip phase'),
                                    ),
                                  ),
                                  PressScale(
                                    child: OutlinedButton.icon(
                                      onPressed: controller.reset,
                                      icon: const Icon(
                                        Icons.restart_alt_rounded,
                                      ),
                                      label: const Text('Reset'),
                                    ),
                                  ),
                                  PressScale(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _showScheduleEditor(context),
                                      icon: const Icon(Icons.tune_rounded),
                                      label: const Text('Tune schedule'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),
                              Text(
                                'Quick schedules',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: _presets
                                    .map(
                                      (preset) => _PresetChoiceButton(
                                        preset: preset,
                                        onPressed: () =>
                                            controller.applySchedule(
                                              focus: preset.focus,
                                              eyeBreak: preset.eyeBreak,
                                            ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 16,
      spacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dev Eye Care',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'A clear, focused timer for the 20-20-20 habit.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showScheduleEditor(BuildContext context) async {
    var focusMinutes = controller.focusDuration.inMinutes.toDouble();
    var breakSeconds = controller.breakDuration.inSeconds.toDouble();

    await showAppDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Tune your schedule'),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keep the default 20-20-20 rule or stretch it into longer Pomodoro-style sessions.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    _SliderLabel(
                      label: 'Focus duration',
                      value: '${focusMinutes.round()} minutes',
                    ),
                    Slider(
                      value: focusMinutes,
                      min: 10,
                      max: 90,
                      divisions: 16,
                      label: '${focusMinutes.round()}m',
                      onChanged: (value) =>
                          setState(() => focusMinutes = value),
                    ),
                    const SizedBox(height: 12),
                    _SliderLabel(
                      label: 'Break duration',
                      value: formatSpokenDuration(
                        Duration(seconds: breakSeconds.round()),
                      ),
                    ),
                    Slider(
                      value: breakSeconds,
                      min: 20,
                      max: 600,
                      divisions: 58,
                      label: formatCompactDuration(
                        Duration(seconds: breakSeconds.round()),
                      ),
                      onChanged: (value) =>
                          setState(() => breakSeconds = value),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    await controller.applySchedule(
                      focus: Duration(minutes: focusMinutes.round()),
                      eyeBreak: Duration(seconds: breakSeconds.round()),
                    );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Apply schedule'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TimerDial extends StatelessWidget {
  const _TimerDial({
    required this.remaining,
    required this.progress,
    required this.accent,
    required this.phaseLabel,
  });

  final Duration remaining;
  final double progress;
  final Color accent;
  final String phaseLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SizedBox(
        width: 320,
        height: 320,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 320,
              height: 320,
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: accent),
                duration: AppMotion.of(context, AppMotion.slow),
                curve: AppMotion.curve,
                builder: (context, color, _) => CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 14,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(color ?? accent),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MotionSwitcher(
                  alignment: Alignment.center,
                  child: Text(
                    phaseLabel,
                    key: ValueKey<String>(phaseLabel),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                MotionSwitcher(
                  duration: AppMotion.fast,
                  slide: false,
                  alignment: Alignment.center,
                  child: Text(
                    formatCountdown(remaining),
                    key: ValueKey<int>(remaining.inSeconds),
                    style: theme.textTheme.displayLarge?.copyWith(fontSize: 54),
                  ),
                ),
                const SizedBox(height: 10),
                Text('Time remaining', style: theme.textTheme.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.headline,
    required this.instruction,
    required this.statusDetail,
    required this.notificationsAvailable,
  });

  final String headline;
  final String instruction;
  final String statusDetail;
  final bool notificationsAvailable;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: MotionSize(
        child: MotionSwitcher(
          alignment: Alignment.topLeft,
          child: Column(
            key: ValueKey<String>('$headline|$statusDetail'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(headline, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(instruction, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 18),
              Text(statusDetail, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
              Text(
                notificationsAvailable
                    ? 'Audible notifications are available for phase changes.'
                    : 'Visual reminders are active. Native notifications depend on the session.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: MotionSwitcher(
        duration: AppMotion.fast,
        child: RichText(
          key: ValueKey<String>('$label:$value'),
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium,
            children: [
              TextSpan(text: '$label: '),
              TextSpan(
                text: value,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetChoiceButton extends StatelessWidget {
  const _PresetChoiceButton({required this.preset, required this.onPressed});

  final _TimerPreset preset;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: SizedBox(
        width: 220,
        child: OutlinedButton(
          onPressed: onPressed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(preset.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                preset.summary,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhasePill extends StatelessWidget {
  const _PhasePill({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _SliderLabel extends StatelessWidget {
  const _SliderLabel({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleLarge),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TimerPreset {
  const _TimerPreset({
    required this.name,
    required this.focus,
    required this.eyeBreak,
    required this.summary,
  });

  final String name;
  final Duration focus;
  final Duration eyeBreak;
  final String summary;
}

const _presets = <_TimerPreset>[
  _TimerPreset(
    name: '20-20-20 default',
    focus: Duration(minutes: 20),
    eyeBreak: Duration(seconds: 20),
    summary: '20 minutes focus, 20 seconds away from the screen.',
  ),
  _TimerPreset(
    name: 'Pomodoro classic',
    focus: Duration(minutes: 25),
    eyeBreak: Duration(minutes: 5),
    summary: '25 minutes focus with a 5 minute recovery break.',
  ),
  _TimerPreset(
    name: 'Deep work',
    focus: Duration(minutes: 50),
    eyeBreak: Duration(minutes: 10),
    summary: 'Long focus block with a longer reset window.',
  ),
];
