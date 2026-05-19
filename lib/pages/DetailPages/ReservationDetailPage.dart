import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/reservation_provider.dart';

class ReservationDetailPage extends StatelessWidget {
  const ReservationDetailPage({super.key});

  @override
  Widget build(BuildContext context) => const _ReservationView();
}

class _ReservationView extends StatelessWidget {
  const _ReservationView();

  Future<void> _pickDate(BuildContext context) async {
    final p = context.read<ReservationProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: p.selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) p.setDate(picked);
  }

  Future<void> _pickTime(BuildContext context, bool isStart) async {
    final p = context.read<ReservationProvider>();
    final cur = isStart ? p.startTime : p.endTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: cur ?? TimeOfDay.now(),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    if (picked.minute != 0) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please choose a full hour (e.g. 10:00, 11:00)'),
      ));
      return;
    }
    if (isStart) {
      p.setStartTime(picked);
    } else {
      p.setEndTime(picked);
    }
  }

  Future<void> _fetchAndNavigate(BuildContext context) async {
    final p = context.read<ReservationProvider>();
    await p.fetchAvailableClasses();
    if (!context.mounted) return;
    if (p.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(p.error!)));
      return;
    }
    if (p.availableClasses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No available classrooms for this slot'),
      ));
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AvailableClassesPage()),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final p = context.read<ReservationProvider>();
    final ok = await p.makeReservation();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? 'Reservation confirmed!'
          : (p.error ?? 'Reservation failed')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text(
          'Make a Reservation',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Image.asset('assets/photos/reservation.jpg', fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.25),
                  Colors.black.withOpacity(0.70),
                ],
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Consumer<ReservationProvider>(
              builder: (ctx, p, _) {
                if (p.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    _GlassSlot(
                      icon: Icons.calendar_today_rounded,
                      label: 'Date',
                      value: p.selectedDate == null
                          ? 'Tap to select date'
                          : p.selectedDate!
                              .toString()
                              .split(' ')[0],
                      onTap: () => _pickDate(ctx),
                      filled: p.selectedDate != null,
                    ),
                    const SizedBox(height: 12),
                    _GlassSlot(
                      icon: Icons.schedule_rounded,
                      label: 'Start Time',
                      value: p.startTime == null
                          ? 'Tap to select start time'
                          : p.startTime!.format(ctx),
                      onTap: () => _pickTime(ctx, true),
                      filled: p.startTime != null,
                    ),
                    const SizedBox(height: 12),
                    _GlassSlot(
                      icon: Icons.schedule_rounded,
                      label: 'End Time',
                      value: p.endTime == null
                          ? 'Tap to select end time'
                          : p.endTime!.format(ctx),
                      onTap: () => _pickTime(ctx, false),
                      filled: p.endTime != null,
                    ),
                    const SizedBox(height: 12),
                    _GlassSlot(
                      icon: Icons.meeting_room_rounded,
                      label: 'Classroom',
                      value: p.selectedClasses.isEmpty
                          ? 'Tap to choose classroom(s)'
                          : p.selectedClasses.join(', '),
                      onTap: () => _fetchAndNavigate(ctx),
                      filled: p.selectedClasses.isNotEmpty,
                    ),
                    const SizedBox(height: 28),
                    // Progress indicators
                    _StepIndicator(provider: p),
                    const SizedBox(height: 20),
                    // Confirm button
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: p.canReserve
                            ? () => _confirm(ctx)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: p.canReserve
                              ? Colors.white
                              : Colors.white30,
                          foregroundColor: const Color(0xFFAE2029),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          disabledBackgroundColor: Colors.white24,
                          disabledForegroundColor: Colors.white54,
                        ),
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text(
                          'Confirm Reservation',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Glass slot card ───────────────────────────────────────────────────────────

class _GlassSlot extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool filled;

  const _GlassSlot({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: filled
                  ? Colors.white.withOpacity(0.22)
                  : Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: filled
                    ? Colors.white.withOpacity(0.5)
                    : Colors.white.withOpacity(0.2),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: filled
                        ? Colors.white.withOpacity(0.3)
                        : Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon,
                      color: Colors.white,
                      size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        value,
                        style: TextStyle(
                          color: filled
                              ? Colors.white
                              : Colors.white.withOpacity(0.5),
                          fontSize: 15,
                          fontWeight: filled
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.white.withOpacity(0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Step indicator ────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final ReservationProvider provider;
  const _StepIndicator({required this.provider});

  @override
  Widget build(BuildContext context) {
    final steps = [
      provider.selectedDate != null,
      provider.startTime != null && provider.endTime != null,
      provider.selectedClasses.isNotEmpty,
    ];
    final done = steps.where((s) => s).length;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: Row(
            children: [
              Text(
                'Step $done of 3',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: done / 3,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Available classes page ────────────────────────────────────────────────────

class AvailableClassesPage extends StatefulWidget {
  const AvailableClassesPage({super.key});

  @override
  State<AvailableClassesPage> createState() => _AvailableClassesPageState();
}

class _AvailableClassesPageState extends State<AvailableClassesPage> {
  late List<String> _local;

  @override
  void initState() {
    super.initState();
    _local = List.of(context.read<ReservationProvider>().selectedClasses);
  }

  void _commit() {
    final p = context.read<ReservationProvider>();
    for (final c in p.availableClasses) {
      final want = _local.contains(c);
      final has = p.selectedClasses.contains(c);
      if (want != has) p.toggleClass(c);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.watch<ReservationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Classrooms'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      body: Column(
        children: [
          // Info bar
          Container(
            width: double.infinity,
            color: scheme.surfaceContainerLow,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              '${p.selectedDate?.toString().split(' ')[0] ?? ''} · '
              '${p.startTime?.format(context) ?? ''} – '
              '${p.endTime?.format(context) ?? ''}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: p.availableClasses.length,
              itemBuilder: (_, i) {
                final name = p.availableClasses[i];
                final sel = _local.contains(name);
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  color: sel
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerLow,
                  child: ListTile(
                    leading: Icon(
                      Icons.meeting_room_outlined,
                      color: sel
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        fontWeight: sel
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: sel
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                    trailing: Checkbox(
                      value: sel,
                      activeColor: scheme.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _local.add(name);
                        } else {
                          _local.remove(name);
                        }
                      }),
                    ),
                    onTap: () => setState(() {
                      if (sel) {
                        _local.remove(name);
                      } else {
                        _local.add(name);
                      }
                    }),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _local.isEmpty ? null : _commit,
            child: Text('Confirm  (${_local.length} selected)'),
          ),
        ),
      ),
    );
  }
}
