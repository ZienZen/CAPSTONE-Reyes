import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../utils/format.dart';

class EventCard extends StatelessWidget {
  final SchoolEvent event;
  final bool going;
  final int count;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const EventCard({
    super.key,
    required this.event,
    required this.going,
    required this.count,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final past = event.startsAt.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DateBadge(date: event.startsAt, dimmed: past),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.schedule,
                      text: formatTime(event.startsAt),
                    ),
                    const SizedBox(height: 2),
                    _InfoRow(icon: Icons.place_outlined, text: event.location),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.people_alt_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text('$count attending'),
                        if (past) ...[
                          const SizedBox(width: 8),
                          const Chip(
                            label: Text('Ended'),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                        ],
                        const Spacer(),
                        going
                            ? FilledButton.tonalIcon(
                                onPressed: onToggle,
                                icon: const Icon(Icons.check, size: 18),
                                label: const Text('Going'),
                              )
                            : FilledButton(
                                onPressed: onToggle,
                                child: const Text('RSVP'),
                              ),
                      ],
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _DateBadge extends StatelessWidget {
  final DateTime date;
  final bool dimmed;
  const _DateBadge({required this.date, required this.dimmed});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = dimmed ? Colors.grey.shade300 : scheme.primaryContainer;
    final fg = dimmed ? Colors.black54 : scheme.onPrimaryContainer;
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            monthAbbr(date),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
