class UserModel {
  String email;
  String role;

  UserModel({required this.email, required this.role});

  factory UserModel.fromMap(Map<String, dynamic> m) {
    return UserModel(email: m['email'] ?? '', role: m['role'] ?? 'student');
  }

  Map<String, dynamic> toMap() => {'email': email, 'role': role};
}

class BookModel {
  String id;
  String title;
  List<UserModel> usuarios;

  BookModel({required this.id, required this.title, required this.usuarios});

  factory BookModel.fromMap(String id, Map<String, dynamic> m) {
    final meta = m['meta'] ?? {};
    final title = meta['title'] ?? '';
    final usuarios = <UserModel>[];
    if (m['usuarios'] is List) {
      for (var u in m['usuarios']) {
        if (u is Map<String, dynamic>) usuarios.add(UserModel.fromMap(Map<String, dynamic>.from(u)));
      }
    }
    return BookModel(id: id, title: title, usuarios: usuarios);
  }

  Map<String, dynamic> toMap() => {
        'meta': {'title': title},
        'usuarios': usuarios.map((u) => u.toMap()).toList(),
      };
}

class BooksRepository {
  Map<String, BookModel> books = {};

  BooksRepository();

  void loadFromMap(Map<String, dynamic> m) {
    books.clear();
    m.forEach((k, v) {
      if (v is Map<String, dynamic>) books[k] = BookModel.fromMap(k, Map<String, dynamic>.from(v));
    });
  }

  Map<String, dynamic> toJsonMap() {
    final out = <String, dynamic>{};
    books.forEach((k, v) => out[k] = v.toMap());
    return out;
  }
}
