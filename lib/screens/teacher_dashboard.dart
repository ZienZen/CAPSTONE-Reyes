import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/event_store.dart';
import '../utils/format.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class TeacherDashboard extends StatefulWidget {
  final EventStore store;
  final VoidCallback onSignOut;
  const TeacherDashboard({
    super.key,
    required this.store,
    required this.onSignOut,
  });

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  String _query = '';

  EventStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    store.load();
  }

  void _open(SchoolEvent event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(store: store, eventId: event.id),
      ),
    );
  }

  Future<void> _createEvent() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventFormScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final query = _query.trim().toLowerCase();
        final events = query.isEmpty
            ? store.events
            : store.events
                .where((event) =>
                    event.title.toLowerCase().contains(query) ||
                    event.location.toLowerCase().contains(query))
                .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Teacher Dashboard'),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: store.load,
              ),
              IconButton(
                tooltip: 'Switch account',
                icon: const Icon(Icons.logout),
                onPressed: widget.onSignOut,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _createEvent,
            icon: const Icon(Icons.add),
            label: const Text('Add event'),
          ),
          body: store.loading
              ? const Center(child: CircularProgressIndicator())
              : store.error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(store.error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            FilledButton(onPressed: store.load, child: const Text('Retry')),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: TextField(
                            onChanged: (value) => setState(() => _query = value),
                            decoration: InputDecoration(
                              hintText: 'Search events',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () => setState(() => _query = ''),
                                    ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: store.load,
                            child: events.isEmpty
                                ? ListView(
                                    children: [
                                      const SizedBox(height: 100),
                                      const Icon(Icons.event_busy,
                                          size: 64, color: Colors.black26),
                                      const SizedBox(height: 12),
                                      Center(
                                        child: Text(_query.isEmpty
                                            ? 'No events yet'
                                            : 'No events match "$_query"'),
                                      ),
                                    ],
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
                                    itemCount: events.length,
                                    itemBuilder: (context, index) {
                                      final event = events[index];
                                      return Card(
                                        child: ListTile(
                                          onTap: () => _open(event),
                                          leading: CircleAvatar(
                                            child: Text('${store.count(event.id)}'),
                                          ),
                                          title: Text(event.title),
                                          subtitle: Text(
                                            '${formatEventTime(event.startsAt)}\n${event.location}',
                                          ),
                                          isThreeLine: true,
                                          trailing: const Icon(Icons.chevron_right),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}
