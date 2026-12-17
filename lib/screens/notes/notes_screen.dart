import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/storage_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> _notes = [];
  String _searchQuery = '';
  bool _isEditing = false;
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  void _loadNotes() {
    setState(() => _notes = StorageService.getNotes());
  }

  List<Map<String, dynamic>> get _filteredNotes {
    if (_searchQuery.isEmpty) return _notes;
    return _notes.where((n) =>
      (n['title'] as String? ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
      (n['content'] as String? ?? '').toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  Future<void> _addNote() async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('New Note'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  filled: true,
                  fillColor: AppTheme.darkSurface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Content',
                  filled: true,
                  fillColor: AppTheme.darkSurface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (titleController.text.isNotEmpty || contentController.text.isNotEmpty) {
                Navigator.pop(context, {
                  'title': titleController.text,
                  'content': contentController.text,
                });
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentColor),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      await StorageService.addNote({
        'title': result['title'] ?? '',
        'content': result['content'] ?? '',
        'pinned': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
      _loadNotes();
    }
  }

  Future<void> _editNote(int index) async {
    final note = _notes[index];
    final titleController = TextEditingController(text: note['title'] ?? '');
    final contentController = TextEditingController(text: note['content'] ?? '');

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Note'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  filled: true,
                  fillColor: AppTheme.darkSurface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Content',
                  filled: true,
                  fillColor: AppTheme.darkSurface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, {
                'title': titleController.text,
                'content': contentController.text,
              });
            },
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentColor),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      await StorageService.updateNote(index, {
        'title': result['title'] ?? '',
        'content': result['content'] ?? '',
        'pinned': note['pinned'] ?? false,
        'createdAt': note['createdAt'] ?? DateTime.now().toIso8601String(),
      });
      _loadNotes();
    }
  }

  Future<void> _deleteNote(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.removeNote(index);
      _loadNotes();
    }
  }

  Future<void> _togglePin(int index) async {
    final note = _notes[index];
    await StorageService.updateNote(index, {
      'title': note['title'],
      'content': note['content'],
      'pinned': !(note['pinned'] ?? false),
      'createdAt': note['createdAt'],
    });
    _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    final displayNotes = _filteredNotes;
    final pinnedNotes = displayNotes.where((n) => n['pinned'] == true).toList();
    final unpinnedNotes = displayNotes.where((n) => n['pinned'] != true).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('NOTES', style: AppTheme.sectionTitle),
                const Spacer(),
                IconButton(
                  onPressed: _addNote,
                  icon: Icon(Icons.add, color: AppTheme.accentColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: Icon(Icons.search, color: AppTheme.textMuted, size: 20),
                filled: true,
                fillColor: AppTheme.darkCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: displayNotes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.note_add, size: 48, color: AppTheme.textMuted),
                          const SizedBox(height: 16),
                          Text(_searchQuery.isEmpty
                              ? 'No notes yet'
                              : 'No matching notes',
                            style: Theme.of(context).textTheme.bodyMedium),
                          if (_searchQuery.isEmpty) ...[
                            const SizedBox(height: 8),
                            FilledButton.icon(
                              onPressed: _addNote,
                              icon: const Icon(Icons.add),
                              label: const Text('Create Note'),
                              style: FilledButton.styleFrom(backgroundColor: AppTheme.accentColor),
                            ),
                          ],
                        ],
                      ),
                    )
                  : ListView(
                      children: [
                        if (pinnedNotes.isNotEmpty) ...[
                          Text('PINNED', style: AppTheme.sectionTitle.copyWith(fontSize: 10)),
                          const SizedBox(height: 8),
                          ...pinnedNotes.map((note) => _buildNoteCard(note)),
                          const SizedBox(height: 16),
                        ],
                        if (unpinnedNotes.isNotEmpty) ...[
                          Text('OTHER', style: AppTheme.sectionTitle.copyWith(fontSize: 10)),
                          const SizedBox(height: 8),
                          ...unpinnedNotes.map((note) => _buildNoteCard(note)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard(Map<String, dynamic> note) {
    final index = _notes.indexOf(note);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => _editNote(index),
        onLongPress: () => _showNoteOptions(index),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.cardDecoration,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note['pinned'] == true)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(Icons.push_pin, size: 14, color: AppTheme.accentColor),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((note['title'] as String? ?? '').isNotEmpty)
                      Text(
                        note['title'],
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if ((note['content'] as String? ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          note['content'],
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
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

  void _showNoteOptions(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                _notes[index]['pinned'] == true ? Icons.push_pin_outlined : Icons.push_pin,
              ),
              title: Text(_notes[index]['pinned'] == true ? 'Unpin' : 'Pin'),
              onTap: () {
                Navigator.pop(context);
                _togglePin(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _editNote(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Color(0xFFEF4444)),
              title: const Text('Delete', style: TextStyle(color: Color(0xFFEF4444))),
              onTap: () {
                Navigator.pop(context);
                _deleteNote(index);
              },
            ),
          ],
        ),
      ),
    );
  }
}
