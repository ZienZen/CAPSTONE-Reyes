import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/event_store.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

/// Screen 2: All Events / My Events tabs, RSVP, and the entry point for Add.
class HomeScreen extends StatefulWidget {
  final EventStore store;
  final VoidCallback onSignOut;
  const HomeScreen({super.key, required this.store, required this.onSignOut});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  EventStore get store => widget.store;
  String _query = '';

  @override
  void initState() {
    super.initState();
    store.load();
  }

  void _toast(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  }

  Future<void> _toggle(SchoolEvent e) async {
    try {
      await store.toggleRsvp(e.id);
    } catch (err) {
      _toast(err);
    }
  }

  void _open(SchoolEvent e) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailScreen(store: store, eventId: e.id)),
    );
  }

  Future<void> _seed() async {
    try {
      await store.seedSamples();
    } catch (err) {
      _toast(err);
    }
  }

  Widget _list(List<SchoolEvent> all, {required String emptyText, bool offerSeed = false}) {
    final q = _query.trim().toLowerCase();
    final events = q.isEmpty
        ? all
        : all
            .where((e) =>
                e.title.toLowerCase().contains(q) || e.location.toLowerCase().contains(q))
            .toList();

    if (events.isEmpty) {
      final searching = q.isNotEmpty && all.isNotEmpty;
      return RefreshIndicator(
        onRefresh: store.load,
        child: ListView(
          children: [
            const SizedBox(height: 100),
            Icon(searching ? Icons.search_off : Icons.event_busy,
                size: 64, color: Colors.black26),
            const SizedBox(height: 12),
            Center(child: Text(searching ? 'No events match "$_query"' : emptyText)),
            if (offerSeed && !searching) ...[
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton.icon(
                  onPressed: _seed,
                  icon: const Icon(Icons.download),
                  label: const Text('Load sample events'),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: store.load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
        itemCount: events.length,
        itemBuilder: (_, i) {
          final e = events[i];
          return EventCard(
            event: e,
            going: store.isGoing(e.id),
            count: store.count(e.id),
            onTap: () => _open(e),
            onToggle: () => _toggle(e),
          );
        },
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: TextField(
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search by title or location',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _query = ''),
                ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final my = store.myEvents;
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('School Events'),
              actions: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text('ID: ${store.studentId}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh),
                  onPressed: store.load,
                ),
                IconButton(
                  tooltip: 'Switch student',
                  icon: const Icon(Icons.logout),
                  onPressed: widget.onSignOut,
                ),
              ],
              bottom: TabBar(
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  const Tab(text: 'All Events'),
                  Tab(text: 'My Events (${my.length})'),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EventFormScreen(store: store)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('New event'),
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
                          _searchBar(),
                          Expanded(
                            child: TabBarView(
                              children: [
                                _list(store.events, emptyText: 'No events yet', offerSeed: true),
                                _list(my, emptyText: "You haven't RSVP'd to any events yet"),
                              ],
                            ),
                          ),
                        ],
                      ),
          ),
        );
      },
    );
  }
}
