import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:today_try/exhibit_form_page.dart';
import 'package:today_try/services/supabase_service.dart';

class ExhibitDetailPage extends StatelessWidget {
  final Map<String, dynamic> exhibitMap;

  const ExhibitDetailPage({super.key, required this.exhibitMap});

  @override
  Widget build(BuildContext context) {
    final title = (exhibitMap['title'] ?? '').toString();
    final tag = (exhibitMap['tag'] ?? 'growth').toString();
    final happened = (exhibitMap['what_happened'] ?? '').toString();
    final changed = (exhibitMap['what_changed'] ?? '').toString();
    final lesson = (exhibitMap['lesson'] ?? '').toString();

    DateTime? created;
    try {
      created = DateTime.tryParse((exhibitMap['created_at'] ?? '').toString());
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: Text(title.isEmpty ? 'Exhibit' : title),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ExhibitFormPage(existing: exhibitMap)),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                _TagChip(tag: tag),
                const SizedBox(width: 10),
                if (created != null)
                  Text(
                    DateFormat('MMM d, yyyy').format(created),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _Section(
              icon: Icons.warning_amber_outlined,
              title: 'What happened?',
              body: happened.isEmpty ? '—' : happened,
            ),
            const SizedBox(height: 12),
            _Section(
              icon: Icons.autorenew_outlined,
              title: 'What changed?',
              body: changed.isEmpty ? '—' : changed,
            ),
            const SizedBox(height: 12),
            _Section(
              icon: Icons.lightbulb_outline,
              title: 'Lesson learned',
              body: lesson.isEmpty ? '—' : lesson,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete exhibit?'),
        content: const Text('This will permanently remove the exhibit.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await SupabaseService.deleteExhibit(id: exhibitMap['id'] as String);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: ${e.toString()}')),
      );
    }
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _Section({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: const TextStyle(color: Colors.white70, height: 1.35)),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String tag;
  const _TagChip({required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.brown.withOpacity(0.25),
        border: Border.all(color: Colors.brown.withOpacity(0.35)),
      ),
      child: Text(tag, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
