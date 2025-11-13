import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesScreen> {
  List<Map<String, String>> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesString = prefs.getString('notes');
    if (notesString != null) {
      final List<dynamic> notesJson = jsonDecode(notesString);
      setState(() {
        _notes = notesJson.map((e) => Map<String, String>.from(e)).toList();
      });
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notes', jsonEncode(_notes));
  }

  void _addNote(String content, String title) {
    final String timestamp =
    DateFormat('MMMM d, yyyy @ h:mma').format(DateTime.now());

    setState(() {
      _notes.add({'content': content, 'timestamp': timestamp, 'title': title});
    });
    _saveNotes();
  }

  void _editNote(int index, String newContent, String newTitle) {
    setState(() {
      _notes[index]['content'] = newContent;
      _notes[index]['title'] = newTitle;
      _notes[index]['timestamp'] =
          DateFormat('MMMM d, yyyy @ h:mma').format(DateTime.now());
    });
    _saveNotes();
  }

  void _deleteNote(int index) {
    setState(() {
      _notes.removeAt(index);
    });
    _saveNotes();
  }

  @override
  Widget build(BuildContext context) {
    return NotesListScreen(
      notes: _notes,
      onAddNote: _addNote,
      onEditNote: _editNote,
      onDeleteNote: _deleteNote,
    );
  }
}

class NotesListScreen extends StatelessWidget {
  final List<Map<String, String>> notes;
  final void Function(String, String) onAddNote;
  final void Function(int, String, String) onEditNote;
  final void Function(int) onDeleteNote;

  const NotesListScreen({
    super.key,
    required this.notes,
    required this.onAddNote,
    required this.onEditNote,
    required this.onDeleteNote,
  });

  static const navyBlue = Color(0xFF0D1C4A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notes', style: TextStyle(color: navyBlue)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: navyBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: notes.isEmpty
            ? const Center(
          child: Text(
            "No notes yet.",
            style: TextStyle(color: navyBlue),
          ),
        )
            : ListView.builder(
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            final title = note['title'] ?? '';
            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty) ...[
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: navyBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    note['content']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: navyBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        note['timestamp']!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: navyBlue,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: navyBlue),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NoteWritingScreen(
                                    initialContent: note['content']!,
                                    initialTitle: title,
                                  ),
                                ),
                              );
                              if (result != null &&
                                  result is Map<String, String>) {
                                onEditNote(index, result['content']!,
                                    result['title']!);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () => onDeleteNote(index),
                          ),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        label: const Text("New Note"),
        icon: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NoteWritingScreen()),
          );
          if (result != null && result is Map<String, String>) {
            onAddNote(result['content']!, result['title']!);
          }
        },
      ),
    );
  }
}

class NoteWritingScreen extends StatefulWidget {
  final String? initialContent;
  final String? initialTitle;

  const NoteWritingScreen({super.key, this.initialContent, this.initialTitle});

  @override
  State<NoteWritingScreen> createState() => _NoteWritingScreenState();
}

class _NoteWritingScreenState extends State<NoteWritingScreen> {
  late final TextEditingController _controller;
  late final TextEditingController _titleController;
  static const navyBlue = Color(0xFF0D1C4A);

  String get timestamp =>
      DateFormat('MMMM d, yyyy @ h:mma').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent ?? '');
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
  }

  void _saveNote() {
    final content = _controller.text.trim();
    final title = _titleController.text.trim();

    if (content.isNotEmpty) {
      Navigator.pop(context, {'content': content, 'title': title});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notes', style: TextStyle(color: navyBlue)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: navyBlue,
        leading: const BackButton(color: navyBlue),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          final buttonHeight = 70.0;
          final paddingVertical = 40.0;
          final writingAreaHeight =
              availableHeight - buttonHeight - paddingVertical - 70;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: availableHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _titleController,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: navyBlue,
                        letterSpacing: 1.5,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Enter title...',
                        hintStyle: TextStyle(color: navyBlue),
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      height: writingAreaHeight > 300 ? writingAreaHeight : 300,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        expands: true,
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration.collapsed(
                          hintText: 'Start typing here...',
                          hintStyle: TextStyle(color: navyBlue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        timestamp,
                        style: const TextStyle(
                          fontSize: 12,
                          color: navyBlue,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _saveNote,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navyBlue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 100, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}