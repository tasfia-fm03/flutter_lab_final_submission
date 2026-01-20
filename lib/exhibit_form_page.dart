import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:today_try/constants/tags.dart';
import 'package:today_try/services/supabase_service.dart';

/// Notes-only form (photos removed for simplicity and Flutter Web compatibility).
class ExhibitFormPage extends StatefulWidget {
  final Map<String, dynamic>? existing; // when editing

  const ExhibitFormPage({super.key, this.existing});

  @override
  State<ExhibitFormPage> createState() => _ExhibitFormPageState();
}

class _ExhibitFormPageState extends State<ExhibitFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _happened;
  late final TextEditingController _changed;
  late final TextEditingController _lesson;

  String _tag = kDryFlowerTags.first;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final m = widget.existing;
    final defaultTitle =
        'Exhibit – ${DateFormat('yyyy-MM-dd').format(DateTime.now())}';

    _title = TextEditingController(
      text: (m?['title'] as String?) ?? defaultTitle,
    );
    _happened = TextEditingController(
      text: (m?['what_happened'] as String?) ?? '',
    );
    _changed = TextEditingController(
      text: (m?['what_changed'] as String?) ?? '',
    );
    _lesson = TextEditingController(
      text: (m?['lesson'] as String?) ?? '',
    );

    final rawTag = (m?['tag'] as String?) ?? kDryFlowerTags.first;
    _tag = kDryFlowerTags.contains(rawTag) ? rawTag : kDryFlowerTags.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _happened.dispose();
    _changed.dispose();
    _lesson.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await SupabaseService.updateExhibit(
          id: widget.existing!['id'] as String,
          title: _title.text.trim(),
          whatHappened: _happened.text.trim(),
          whatChanged: _changed.text.trim(),
          lesson: _lesson.text.trim(),
          tag: _tag,
        );
      } else {
        await SupabaseService.createExhibit(
          title: _title.text.trim(),
          whatHappened: _happened.text.trim(),
          whatChanged: _changed.text.trim(),
          lesson: _lesson.text.trim(),
          tag: _tag,
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = _isEdit ? 'Edit Exhibit' : 'New Exhibit';

    return Scaffold(
      appBar: AppBar(title: Text(pageTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  value: _tag,
                  items: kDryFlowerTags
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _tag = v ?? _tag),
                  decoration: const InputDecoration(
                    labelText: 'Dry flower tag',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _happened,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'What happened?',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'This field is required';
                    if (value.length < 10) {
                      return 'Write at least 10 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _changed,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'What changed?',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'This field is required';
                    if (value.length < 10) {
                      return 'Write at least 10 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _lesson,
                  minLines: 1,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Lesson learned (one line)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'Lesson is required';
                    if (value.length < 5) return 'Write a short lesson';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Saving...' : 'Save Exhibit'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
