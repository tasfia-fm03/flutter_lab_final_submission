import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:today_try/constants/tags.dart';
import 'package:today_try/exhibit_detail_page.dart';
import 'package:today_try/exhibit_form_page.dart';
import 'package:today_try/profile_page.dart';
import 'package:today_try/services/supabase_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  String _query = '';
  String? _tagFilter;

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.playfairDisplay(
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'My Museum' : 'Dry Flower Shelf', style: titleStyle),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_tab == 0) _buildSearchAndFilter(),
            Expanded(
              child: _tab == 0 ? _buildMuseumList() : _buildTagShelf(),
            ),
          ],
        ),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExhibitFormPage()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('New Exhibit'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Museum'),
          BottomNavigationBarItem(icon: Icon(Icons.local_florist_outlined), label: 'Tags'),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search by title, lesson, or tag...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _tagFilter == null,
                  onTap: () => setState(() => _tagFilter = null),
                ),
                const SizedBox(width: 8),
                ...kDryFlowerTags.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChip(
                      label: t,
                      selected: _tagFilter == t,
                      onTap: () => setState(() => _tagFilter = t),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMuseumList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: SupabaseService.streamMyExhibits(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final rows = snapshot.data ?? [];

        final filtered = rows.where((m) {
          final tag = (m['tag'] ?? '').toString().toLowerCase();
          if (_tagFilter != null && tag != _tagFilter) return false;

          if (_query.isEmpty) return true;
          final title = (m['title'] ?? '').toString().toLowerCase();
          final lesson = (m['lesson'] ?? '').toString().toLowerCase();
          final happened = (m['what_happened'] ?? '').toString().toLowerCase();
          return title.contains(_query) || lesson.contains(_query) || tag.contains(_query) || happened.contains(_query);
        }).toList();

        if (filtered.isEmpty) {
          return _emptyState();
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 90),
          itemCount: filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final m = filtered[index];
            final title = (m['title'] ?? '').toString();
            final tag = (m['tag'] ?? 'growth').toString();
            final lesson = (m['lesson'] ?? '').toString();

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExhibitDetailPage(exhibitMap: m),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.article_outlined, color: Colors.white70),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              title.isEmpty ? 'Untitled Exhibit' : title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _TagChip(tag: tag),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lesson.isEmpty ? 'No lesson added yet.' : lesson,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.museum_outlined, size: 56, color: Colors.white60),
            const SizedBox(height: 12),
            const Text(
              'No exhibits yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first exhibit: what happened, what changed, and one lesson.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagShelf() {
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: kDryFlowerTags.length,
      itemBuilder: (context, index) {
        final tag = kDryFlowerTags[index];
        return InkWell(
          onTap: () => setState(() {
            _tab = 0;
            _tagFilter = tag;
          }),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_florist, size: 36, color: Colors.white70),
                  const SizedBox(height: 8),
                  Text(tag, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Tap to view', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TagChip extends StatelessWidget {
  final String tag;
  const _TagChip({required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.brown.withOpacity(0.25),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.brown.withOpacity(0.35)),
      ),
      child: Text(
        tag,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected ? Colors.brown.withOpacity(0.35) : Colors.white10,
          border: Border.all(color: selected ? Colors.brown.withOpacity(0.55) : Colors.white12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }
}
