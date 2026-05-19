import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/building.dart';
import '../../models/comment.dart';
import '../../providers/campus_provider.dart';
import '../../providers/reservation_provider.dart';
import '../../services/api_client.dart';

class CampusMapDetailPage extends StatefulWidget {
  const CampusMapDetailPage({super.key});

  @override
  State<CampusMapDetailPage> createState() => _CampusMapDetailPageState();
}

class _CampusMapDetailPageState extends State<CampusMapDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<CampusProvider>().fetchBuildings());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Map')),
      body: Consumer<CampusProvider>(
        builder: (_, p, __) {
          if (p.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (p.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 48, color: scheme.error),
                  const SizedBox(height: 12),
                  Text(p.error!,
                      style:
                          TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => p.fetchBuildings(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                    style: FilledButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12)),
                  ),
                ],
              ),
            );
          }
          if (p.buildings.isEmpty) {
            return const Center(child: Text('No buildings available'));
          }

          int startId = 1;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: p.buildings.length,
            itemBuilder: (_, i) {
              final b = p.buildings[i];
              final thisStart = startId;
              startId += b.classNames.length;

              return _BuildingCard(
                building: b,
                startClassId: thisStart,
              );
            },
          );
        },
      ),
    );
  }
}

// ── Building card ─────────────────────────────────────────────────────────────

class _BuildingCard extends StatelessWidget {
  final Building building;
  final int startClassId;
  const _BuildingCard(
      {required this.building, required this.startClassId});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PageManager(
              building: building,
              startClassId: startClassId,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Building image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  building.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(Icons.apartment_rounded,
                        size: 48, color: scheme.onSurfaceVariant),
                  ),
                  loadingBuilder: (_, child, progress) =>
                      progress == null
                          ? child
                          : Container(
                              color: scheme.surfaceContainerHighest,
                              child: const Center(
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              ),
                            ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          building.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.meeting_room_outlined,
                                size: 14,
                                color: scheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(
                              '${building.classNames.length} rooms',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.chevron_right_rounded,
                        color: scheme.onPrimaryContainer),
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

// ── Room list ─────────────────────────────────────────────────────────────────

class PageManager extends StatelessWidget {
  final Building building;
  final int startClassId;
  const PageManager(
      {super.key, required this.building, required this.startClassId});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Rooms — ${building.name}')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: building.classNames.length,
        itemBuilder: (_, i) {
          final classId = startClassId + i;
          final name = building.classNames[i];

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.meeting_room_rounded,
                    color: scheme.onSecondaryContainer, size: 20),
              ),
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text('Room $classId'),
              trailing:
                  Icon(Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DynamicPage(
                    buildingId: building.id,
                    classId: classId,
                    className: name,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Room options ──────────────────────────────────────────────────────────────

class DynamicPage extends StatelessWidget {
  final int buildingId;
  final int classId;
  final String className;

  const DynamicPage({
    super.key,
    required this.buildingId,
    required this.classId,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$className · Room $classId')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _OptionCard(
              icon: Icons.comment_rounded,
              title: 'Comments',
              subtitle: 'View and add comments for this room',
              color: const Color(0xFF7C3AED),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CommentPage(
                    buildingId: buildingId,
                    classId: classId,
                    className: className,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _OptionCard(
              icon: Icons.calendar_month_rounded,
              title: 'Reservation Status',
              subtitle: 'See reserved time slots for this room',
              color: const Color(0xFF3A5BF0),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DynamicPageofReservation(
                    buildingId: buildingId,
                    classId: classId,
                    className: className,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withOpacity(0.18)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w700, color: color.withOpacity(0.9))),
        subtitle: Text(subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        trailing: Icon(Icons.chevron_right_rounded,
            color: color.withOpacity(0.5)),
        onTap: onTap,
      ),
    );
  }
}

// ── Comments page ─────────────────────────────────────────────────────────────

class CommentPage extends StatefulWidget {
  final int buildingId;
  final int classId;
  final String className;

  const CommentPage({
    super.key,
    required this.buildingId,
    required this.classId,
    required this.className,
  });

  @override
  State<CommentPage> createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<Comment> _comments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await context
          .read<CampusProvider>()
          .fetchComments(widget.buildingId, widget.classId);
      if (!mounted) return;
      setState(() { _comments = list; _loading = false; });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    try {
      await context.read<CampusProvider>().addComment(
          widget.buildingId, widget.classId, text);
      if (!mounted) return;
      setState(() {
        _comments.add(Comment(text: text, timestamp: DateTime.now()));
        _ctrl.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(widget.className)),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.forum_outlined,
                                size: 48,
                                color: scheme.onSurfaceVariant
                                    .withOpacity(0.4)),
                            const SizedBox(height: 10),
                            Text('No comments yet',
                                style: TextStyle(
                                    color: scheme.onSurfaceVariant)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.all(12),
                        itemCount: _comments.length,
                        itemBuilder: (_, i) {
                          final c = _comments[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.text,
                                    style: const TextStyle(fontSize: 14)),
                                const SizedBox(height: 6),
                                Text(
                                  '${c.timestamp.day}.${c.timestamp.month}.${c.timestamp.year} '
                                  '${c.timestamp.hour.toString().padLeft(2, '0')}:'
                                  '${c.timestamp.minute.toString().padLeft(2, '0')}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                          color:
                                              scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
          // Comment input
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Write a comment…',
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _send,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Icon(Icons.send_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reservation status page ───────────────────────────────────────────────────

class DynamicPageofReservation extends StatefulWidget {
  final int buildingId;
  final int classId;
  final String className;

  const DynamicPageofReservation({
    super.key,
    required this.buildingId,
    required this.classId,
    required this.className,
  });

  @override
  State<DynamicPageofReservation> createState() =>
      _DynamicPageofReservationState();
}

class _DynamicPageofReservationState
    extends State<DynamicPageofReservation> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context
        .read<ReservationProvider>()
        .fetchClassStatus(widget.classId));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.className} · Status')),
      body: Consumer<ReservationProvider>(
        builder: (_, p, __) {
          if (p.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (p.error != null) {
            return Center(child: Text('Error: ${p.error}'));
          }
          if (p.classStatus.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      size: 52, color: scheme.primary),
                  const SizedBox(height: 12),
                  Text('No reservations found',
                      style:
                          TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: p.classStatus.length,
            itemBuilder: (_, i) {
              final r = p.classStatus[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.block_rounded,
                        color: scheme.onErrorContainer, size: 18),
                  ),
                  title: Text(
                    '${r.startTime.substring(0, 5)} – ${r.endTime.substring(0, 5)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(r.date),
                  trailing: Chip(
                    label: const Text('Reserved',
                        style: TextStyle(fontSize: 11)),
                    backgroundColor: scheme.errorContainer,
                    labelStyle:
                        TextStyle(color: scheme.onErrorContainer),
                    padding: EdgeInsets.zero,
                    side: BorderSide.none,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
