import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/events_provider.dart';
import '../../models/event.dart';
import '../homescreen.dart';
import '../../theme/transitions.dart';

class EventCreatorApp extends StatelessWidget {
  const EventCreatorApp({super.key});

  @override
  Widget build(BuildContext context) => const EventControllerPage();
}

class EventControllerPage extends StatefulWidget {
  const EventControllerPage({super.key});

  @override
  State<EventControllerPage> createState() => _EventControllerPageState();
}

class _EventControllerPageState extends State<EventControllerPage> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _format = DateFormat("yyyy-MM-dd HH:mm:ss");
  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<EventsProvider>().fetchEvents());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    DateTime? current;
    if (_dateCtrl.text.isNotEmpty) {
      try { current = _format.parse(_dateCtrl.text); } catch (_) {}
    }
    if (!mounted) return;
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      initialDate: current ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current ?? DateTime.now()),
    );
    final combined = time == null
        ? date
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
    _dateCtrl.text = _format.format(combined);
  }

  Future<void> _submit() async {
    final p = context.read<EventsProvider>();
    final ok = await p.createEvent(
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      dateTime: _dateCtrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Event created!' : (p.error ?? 'Failed')),
    ));
    if (ok) {
      _nameCtrl.clear();
      _descCtrl.clear();
      _dateCtrl.clear();
      setState(() => _showForm = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            AppRoute.fade(const HomeScreen()),
            (_) => false,
          ),
        ),
        actions: [
          if (!wide)
            IconButton(
              icon: Icon(_showForm ? Icons.close : Icons.add_circle_outline_rounded),
              tooltip: _showForm ? 'Cancel' : 'New Event',
              onPressed: () => setState(() => _showForm = !_showForm),
            ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                SizedBox(
                    width: 320,
                    child: _CreateForm(
                      nameCtrl: _nameCtrl,
                      descCtrl: _descCtrl,
                      dateCtrl: _dateCtrl,
                      onPickDate: _pickDateTime,
                      onSubmit: _submit,
                    )),
                VerticalDivider(width: 1, color: scheme.outlineVariant),
                const Expanded(child: _EventList()),
              ],
            )
          : Column(
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  child: _showForm
                      ? _CreateForm(
                          nameCtrl: _nameCtrl,
                          descCtrl: _descCtrl,
                          dateCtrl: _dateCtrl,
                          onPickDate: _pickDateTime,
                          onSubmit: _submit,
                        )
                      : const SizedBox.shrink(),
                ),
                const Expanded(child: _EventList()),
              ],
            ),
      floatingActionButton: !wide && !_showForm
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _showForm = true),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Event'),
            )
          : null,
    );
  }
}

// ── Create form ───────────────────────────────────────────────────────────────

class _CreateForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController descCtrl;
  final TextEditingController dateCtrl;
  final VoidCallback onPickDate;
  final VoidCallback onSubmit;

  const _CreateForm({
    required this.nameCtrl,
    required this.descCtrl,
    required this.dateCtrl,
    required this.onPickDate,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surfaceContainerLow,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Create Event',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: scheme.onSurface)),
          const SizedBox(height: 16),
          TextField(
            controller: nameCtrl,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Event Name',
              prefixIcon: Icon(Icons.event_note_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descCtrl,
            textInputAction: TextInputAction.next,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description',
              prefixIcon: Icon(Icons.description_outlined),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onPickDate,
            child: AbsorbPointer(
              child: TextField(
                controller: dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Date & Time',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: onSubmit,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Create'),
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Event list ────────────────────────────────────────────────────────────────

class _EventList extends StatelessWidget {
  const _EventList();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Consumer<EventsProvider>(
      builder: (_, p, __) {
        if (p.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (p.events.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.event_busy_outlined,
                    size: 56, color: scheme.onSurfaceVariant.withOpacity(0.5)),
                const SizedBox(height: 12),
                Text('No events yet',
                    style: TextStyle(
                        color: scheme.onSurfaceVariant, fontSize: 15)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          itemCount: p.events.length,
          itemBuilder: (_, i) => _EventCard(event: p.events[i]),
        );
      },
    );
  }
}

class _EventCard extends StatelessWidget {
  final Event event;
  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.event_rounded,
                  color: scheme.onPrimaryContainer, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700),
                  ),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      event.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 13,
                          color: scheme.onSurfaceVariant.withOpacity(0.7)),
                      const SizedBox(width: 4),
                      Text(
                        event.dateTime,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
