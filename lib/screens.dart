import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'models.dart';
import 'store.dart';
import 'package:file_picker/file_picker.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({Key? key}) : super(key: key);

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_started) {
        _started = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = Provider.of<BooksStore>(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Books'),
          Text(
            store.currentFilePath != null ? 'File: ${store.currentFilePath}' : 'No file opened',
            style: const TextStyle(fontSize: 12),
          )
        ]),
        actions: [
            IconButton(
              icon: const Icon(Icons.folder_open),
              tooltip: 'Open JSON file',
              onPressed: () async {
                final store = Provider.of<BooksStore>(context, listen: false);
                final result = await FilePicker.platform.pickFiles(
                  allowMultiple: false,
                  type: FileType.custom,
                  allowedExtensions: ['json'],
                );
                if (result == null) return;
                // On Flutter web `result.files.single.path` is null. Read bytes instead.
                if (kIsWeb) {
                  final bytes = result.files.single.bytes;
                  if (bytes == null) return;
                  final body = utf8.decode(bytes);
                  try {
                    final decoded = json.decode(body);
                    if (decoded is Map<String, dynamic>) {
                      store.loadFromMap(Map<String, dynamic>.from(decoded));
                    }
                  } catch (e) {
                    // ignore JSON errors here, the store exposes lastError if needed
                  }
                } else {
                  final path = result.files.single.path;
                  if (path == null) return;
                  await store.loadFromFilePath(path);
                }
              },
            ),
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'export') _showExport(context, store);
            },
            itemBuilder: (c) => [const PopupMenuItem(value: 'export', child: Text('Export JSON'))],
          ),
        ],
      ),
      body: SafeArea(
        child: store.loading
            ? const Center(child: CircularProgressIndicator())
            : _buildList(context, store),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddBook(context, store),
      ),
    );
  }

  Widget _buildList(BuildContext context, BooksStore store) {
    final books = store.repo.books.values.toList();
    if (books.isEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('No books loaded', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 12),
          const Text('Open a JSON file (top-right folder) to load data.'),
        ]),
      ));
    }
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (c, i) {
        final b = books[i];
        return ListTile(
          title: Text(b.title.isNotEmpty ? b.title : b.id),
          subtitle: Text('${b.usuarios.length} users'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: b.id))),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditBook(context, store, b)),
            IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => store.removeBook(b.id)),
          ]),
        );
      },
    );
  }

  void _showAddBook(BuildContext context, BooksStore store) {
    final idCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Add Book'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: idCtrl, decoration: const InputDecoration(labelText: 'Code')),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              ]),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () {
                      final id = idCtrl.text.trim();
                      final t = titleCtrl.text.trim();
                      if (id.isNotEmpty) store.addBook(id, t);
                      Navigator.pop(context);
                    },
                    child: const Text('Add'))
              ],
            ));
  }

  void _showEditBook(BuildContext context, BooksStore store, BookModel b) {
    final titleCtrl = TextEditingController(text: b.title);
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Edit Book Title'),
              content: TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () {
                      store.updateBookTitle(b.id, titleCtrl.text.trim());
                      Navigator.pop(context);
                    },
                    child: const Text('Save'))
              ],
            ));
  }

  void _showExport(BuildContext context, BooksStore store) {
    final json = store.exportJsonString();
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Export JSON'),
              content: SizedBox(width: 600, height: 400, child: SingleChildScrollView(child: SelectableText(json))),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                TextButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: json));
                      Navigator.pop(context);
                    },
                    child: const Text('Copy'))
              ],
            ));
  }
  // Example data loader removed — loading is only via user-selected JSON file.
}

class BookDetailScreen extends StatelessWidget {
  final String bookId;
  const BookDetailScreen({Key? key, required this.bookId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final store = Provider.of<BooksStore>(context);
    final book = store.repo.books[bookId];
    if (book == null) return Scaffold(body: Center(child: Text('Book not found')));
    return Scaffold(
      appBar: AppBar(title: Text(book.title.isNotEmpty ? book.title : book.id)),
      body: ListView.builder(
        itemCount: book.usuarios.length,
        itemBuilder: (c, i) {
          final u = book.usuarios[i];
          return ListTile(
            title: Text(u.email),
            subtitle: Text(u.role),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.edit), onPressed: () => _showEditUser(context, store, bookId, i)),
              IconButton(icon: const Icon(Icons.delete), onPressed: () => store.removeUser(bookId, i)),
            ]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.person_add),
        onPressed: () => _showAddUser(context, store, bookId),
      ),
    );
  }

  void _showAddUser(BuildContext context, BooksStore store, String bookId) {
    final emailCtrl = TextEditingController();
    String selectedRole = 'student';
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Add User'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'student', child: Text('student')),
                    DropdownMenuItem(value: 'teacher', child: Text('teacher')),
                  ],
                  onChanged: (v) {
                    if (v != null) selectedRole = v;
                  },
                ),
              ]),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () {
                      final e = emailCtrl.text.trim();
                      final r = selectedRole;
                      if (e.isNotEmpty) store.addUser(bookId, e, r);
                      Navigator.pop(context);
                    },
                    child: const Text('Add'))
              ],
            ));
  }

  void _showEditUser(BuildContext context, BooksStore store, String bookId, int idx) {
    final book = store.repo.books[bookId]!;
    final user = book.usuarios[idx];
    final emailCtrl = TextEditingController(text: user.email);
    String selectedRole = user.role;
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Edit User'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'student', child: Text('student')),
                    DropdownMenuItem(value: 'teacher', child: Text('teacher')),
                  ],
                  onChanged: (v) {
                    if (v != null) selectedRole = v;
                  },
                ),
              ]),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () {
                      store.updateUser(bookId, idx, emailCtrl.text.trim(), selectedRole);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'))
              ],
            ));
  }
}
