// import '../models/user_model.dart';
// import 'database_helper.dart';
//
// class AuthService {
//   AuthService._internal();
//   static final AuthService instance = AuthService._internal();
//
//   final DatabaseHelper _dbHelper = DatabaseHelper.instance;
//
//   /// Մուտք համակարգ՝ էլ. փոստով և գաղտնաբառով
//   Future<UserModel?> login(String email, String password) async {
//     final db = await _dbHelper.database;
//     final normalizedEmail = email.trim().toLowerCase();
//
//     final result = await db.query(
//       'users',
//       where: 'LOWER(email) = ? AND password = ?',
//       whereArgs: [normalizedEmail, password.trim()],
//       limit: 1,
//     );
//
//     if (result.isEmpty) return null;
//     return UserModel.fromMap(result.first);
//   }
//
//   /// Նոր օգտատիրոջ գրանցում SQLite բազայում
//   Future<UserModel> register({
//     required String fullName,
//     required String email,
//     required String password,
//   }) async {
//     final db = await _dbHelper.database;
//     final normalizedEmail = email.trim().toLowerCase();
//
//     final existing = await db.query(
//       'users',
//       where: 'LOWER(email) = ?',
//       whereArgs: [normalizedEmail],
//       limit: 1,
//     );
//
//     if (existing.isNotEmpty) {
//       throw Exception('Այս էլ. փոստով օգտատեր արդեն գրանցված է');
//     }
//
//     final userMap = {
//       'fullName': fullName.trim(),
//       'email': normalizedEmail,
//       'password': password.trim(),
//     };
//
//     final id = await db.insert('users', userMap);
//
//     return UserModel(
//       id: id,
//       fullName: fullName.trim(),
//       email: normalizedEmail,
//       password: password.trim(),
//     );
//   }
//
//   /// Օգտատիրոջ պրոֆիլի տվյալների թարմացում
//   Future<UserModel> updateUser(UserModel user) async {
//     final db = await _dbHelper.database;
//     final normalizedEmail = user.email.trim().toLowerCase();
//
//     final existing = await db.query(
//       'users',
//       where: 'LOWER(email) = ? AND id != ?',
//       whereArgs: [normalizedEmail, user.id],
//       limit: 1,
//     );
//
//     if (existing.isNotEmpty) {
//       throw Exception('Այս էլ. փոստը արդեն զբաղված է մեկ այլ օգտատիրոջ կողմից');
//     }
//
//     final updated = UserModel(
//       id: user.id,
//       fullName: user.fullName.trim(),
//       email: normalizedEmail,
//       password: user.password,
//     );
//
//     await db.update(
//       'users',
//       updated.toMap(),
//       where: 'id = ?',
//       whereArgs: [user.id],
//     );
//
//     return updated;
//   }
// }

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthService {
  AuthService._internal();
  static final AuthService instance = AuthService._internal();

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<UserModel?> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();

    final result = await _supabase
        .from('users')
        .select()
        .eq('email', normalizedEmail)
        .eq('password', password.trim())
        .limit(1);

    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await _supabase
        .from('users')
        .select('id')
        .eq('email', normalizedEmail)
        .limit(1);

    if (existing.isNotEmpty) {
      throw Exception('Այս էլ. փոստով օգտատեր արդեն գրանցված է');
    }

    final inserted = await _supabase
        .from('users')
        .insert({
      'fullName': fullName.trim(),
      'email': normalizedEmail,
      'password': password.trim(),
    })
        .select()
        .single();

    return UserModel.fromMap(inserted);
  }

  Future<UserModel> updateUser(UserModel user) async {
    final normalizedEmail = user.email.trim().toLowerCase();

    final existing = await _supabase
        .from('users')
        .select('id')
        .eq('email', normalizedEmail)
        .neq('id', user.id!)
        .limit(1);

    if (existing.isNotEmpty) {
      throw Exception('Այս էլ. փոստը արդեն զբաղված է մեկ այլ օգտատիրոջ կողմից');
    }

    final updated = UserModel(
      id: user.id,
      fullName: user.fullName.trim(),
      email: normalizedEmail,
      password: user.password,
    );

    final data = updated.toMap()..remove('id');
    if (updated.password == null) {
      data.remove('password');
    }

    await _supabase
        .from('users')
        .update(data)
        .eq('id', user.id!);

    return updated;
  }
}