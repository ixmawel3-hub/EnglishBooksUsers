import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'models.dart';

class BooksStore extends ChangeNotifier {
  final BooksRepository repo = BooksRepository();
  bool loading = false;
  String? lastError;
  String? currentFilePath;

  BooksStore();

  /// Load JSON from a local file named `efb5e.json`.
  /// The loader searches upward from the current working directory and
  /// also checks the app container Data path to be robust when running
  /// on macOS. If not found, nothing is loaded.
  // Loading is done only via explicit file selection by the user

  /// Load JSON from an explicit file path selected by the user.
  Future<void> loadFromFilePath(String path) async {
    loading = true;
    lastError = null;
    notifyListeners();
    try {
      final f = File(path);
      if (!await f.exists()) {
        lastError = 'File not found: $path';
      } else {
        final body = await f.readAsString();
        final decoded = json.decode(body);
        if (decoded is Map<String, dynamic>) {
          repo.loadFromMap(Map<String, dynamic>.from(decoded));
          currentFilePath = path;
        } else {
          lastError = 'Unexpected JSON structure in $path';
        }
      }
    } catch (e) {
      lastError = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _persistToCurrentFile() async {
    if (currentFilePath == null) return;
    try {
      final f = File(currentFilePath!);
      final body = JsonEncoder.withIndent('  ').convert(repo.toJsonMap());
      await f.writeAsString(body);
    } catch (e) {
      lastError = 'Save failed: $e';
    }
    notifyListeners();
  }

  /// Load from an in-memory map (useful for sample data or testing)
  void loadFromMap(Map<String, dynamic> m) {
    repo.loadFromMap(Map<String, dynamic>.from(m));
    notifyListeners();
  }

  void addBook(String id, String title) {
    repo.books[id] = BookModel(id: id, title: title, usuarios: []);
    notifyListeners();
    // auto-save to opened file
    // ignore: unawaited_futures
    _persistToCurrentFile();
  }

  void updateBookTitle(String id, String title) {
    final b = repo.books[id];
    if (b != null) {
      b.title = title;
      notifyListeners();
      // ignore: unawaited_futures
      _persistToCurrentFile();
    }
  }

  void removeBook(String id) {
    repo.books.remove(id);
    notifyListeners();
    // ignore: unawaited_futures
    _persistToCurrentFile();
  }

  void addUser(String bookId, String email, String role) {
    final b = repo.books[bookId];
    if (b == null) return;
    b.usuarios.add(UserModel(email: email, role: role));
    notifyListeners();
    // ignore: unawaited_futures
    _persistToCurrentFile();
  }

  void updateUser(String bookId, int idx, String email, String role) {
    final b = repo.books[bookId];
    if (b == null) return;
    if (idx < 0 || idx >= b.usuarios.length) return;
    b.usuarios[idx].email = email;
    b.usuarios[idx].role = role;
    notifyListeners();
    // ignore: unawaited_futures
    _persistToCurrentFile();
  }

  void removeUser(String bookId, int idx) {
    final b = repo.books[bookId];
    if (b == null) return;
    if (idx < 0 || idx >= b.usuarios.length) return;
    b.usuarios.removeAt(idx);
    notifyListeners();
    // ignore: unawaited_futures
    _persistToCurrentFile();
  }

  String exportJsonString() {
    final map = repo.toJsonMap();
    return JsonEncoder.withIndent('  ').convert(map);
  }
}
