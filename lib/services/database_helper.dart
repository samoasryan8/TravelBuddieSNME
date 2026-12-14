// import 'package:flutter/foundation.dart';
// import 'package:path/path.dart';
// import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
//
// class DatabaseHelper {
//   DatabaseHelper._internal();
//   static final DatabaseHelper instance = DatabaseHelper._internal();
//
//   static const String _databaseName = 'travel_buddie.db';
//   static const int _databaseVersion = 1;
//
//   Database? _database;
//
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }
//
//   Future<Database> _initDatabase() async {
//     if (kIsWeb) {
//       databaseFactory = databaseFactoryFfiWeb;
//     } else if (defaultTargetPlatform == TargetPlatform.windows ||
//         defaultTargetPlatform == TargetPlatform.linux ||
//         defaultTargetPlatform == TargetPlatform.macOS) {
//       sqfliteFfiInit();
//       databaseFactory = databaseFactoryFfi;
//     }
//
//     final path = kIsWeb
//         ? _databaseName
//         : join(await getDatabasesPath(), _databaseName);
//
//     return await openDatabase(
//       path,
//       version: _databaseVersion,
//       onConfigure: (db) async {
//         await db.execute('PRAGMA foreign_keys = ON');
//       },
//       onCreate: _onCreate,
//     );
//   }
//
//   Future<void> _onCreate(Database db, int version) async {
//     // 1. Օգտատերերի աղյուսակ
//     await db.execute('''
//       CREATE TABLE users (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         fullName TEXT NOT NULL,
//         email TEXT NOT NULL UNIQUE,
//         password TEXT NOT NULL
//       )
//     ''');
//
//     // 2. Ճանապարհորդությունների աղյուսակ
//     await db.execute('''
//       CREATE TABLE trips (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         userId INTEGER NOT NULL,
//         title TEXT NOT NULL,
//         destination TEXT NOT NULL,
//         startDate TEXT NOT NULL,
//         endDate TEXT NOT NULL,
//         totalBudget REAL NOT NULL,
//         coverImageUrl TEXT,
//         isCompleted INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
//       )
//     ''');
//
//     // 3. Ուղևորության օրերի գործողությունների աղյուսակ
//     await db.execute('''
//       CREATE TABLE activities (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         tripId INTEGER NOT NULL,
//         dayNumber INTEGER NOT NULL,
//         title TEXT NOT NULL,
//         time TEXT NOT NULL,
//         location TEXT,
//         notes TEXT,
//         isDone INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (tripId) REFERENCES trips (id) ON DELETE CASCADE
//       )
//     ''');
//
//     // 4. Ցանկալի և այցելված վայրերի աղյուսակ
//     await db.execute('''
//       CREATE TABLE places (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         userId INTEGER NOT NULL,
//         name TEXT NOT NULL,
//         countryOrCity TEXT NOT NULL,
//         description TEXT,
//         imageUrl TEXT,
//         isVisited INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
//       )
//     ''');
//
//     // 5. Անհրաժեշտ իրերի ցանկի աղյուսակ
//     await db.execute('''
//       CREATE TABLE packing_items (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         tripId INTEGER NOT NULL,
//         title TEXT NOT NULL,
//         category TEXT NOT NULL,
//         isPacked INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (tripId) REFERENCES trips (id) ON DELETE CASCADE
//       )
//     ''');
//
//     // 6. Բյուջեի և ծախսերի աղյուսակ
//     await db.execute('''
//       CREATE TABLE expenses (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         tripId INTEGER NOT NULL,
//         title TEXT NOT NULL,
//         amount REAL NOT NULL,
//         category TEXT NOT NULL,
//         date TEXT NOT NULL,
//         FOREIGN KEY (tripId) REFERENCES trips (id) ON DELETE CASCADE
//       )
//     ''');
//
//     await _seedInitialData(db);
//   }
//
//   /// Նախնական Demo տվյալների լցոնում՝ բազայի առաջին ստեղծման ժամանակ
//   Future<void> _seedInitialData(Database db) async {
//     final userId = await db.insert('users', {
//       'fullName': 'Արամ Հակոբյան',
//       'email': 'demo@travelbuddie.am',
//       'password': '123456',
//     });
//
//     final dilijanTripId = await db.insert('trips', {
//       'userId': userId,
//       'title': 'Հանգիստ Դիլիջանում',
//       'destination': 'Դիլիջան, Հայաստան',
//       'startDate': DateTime(2026, 6, 12).toIso8601String(),
//       'endDate': DateTime(2026, 6, 15).toIso8601String(),
//       'totalBudget': 120000.0,
//       'isCompleted': 0,
//     });
//
//     final romeTripId = await db.insert('trips', {
//       'userId': userId,
//       'title': 'Ամառային ուղևորություն Հռոմ',
//       'destination': 'Հռոմ, Իտալիա',
//       'startDate': DateTime(2026, 7, 20).toIso8601String(),
//       'endDate': DateTime(2026, 7, 26).toIso8601String(),
//       'totalBudget': 650000.0,
//       'isCompleted': 0,
//     });
//
//     await db.insert('trips', {
//       'userId': userId,
//       'title': 'Աշնանային Թբիլիսի',
//       'destination': 'Թբիլիսի, Վրաստան',
//       'startDate': DateTime(2025, 10, 4).toIso8601String(),
//       'endDate': DateTime(2025, 10, 8).toIso8601String(),
//       'totalBudget': 210000.0,
//       'isCompleted': 1,
//     });
//
//     await db.insert('activities', {
//       'tripId': dilijanTripId,
//       'dayNumber': 1,
//       'title': 'Ժամանում և տեղավորում հյուրատանը',
//       'time': '11:00',
//       'location': 'Կենտրոնական հյուրատուն',
//       'notes': null,
//       'isDone': 1,
//     });
//     await db.insert('activities', {
//       'tripId': dilijanTripId,
//       'dayNumber': 1,
//       'title': 'Զբոսանք Հին Դիլիջանում և ընթրիք',
//       'time': '18:30',
//       'location': 'Շարամբեյան փողոց',
//       'notes': 'Նախապես սեղան ամրագրել',
//       'isDone': 0,
//     });
//     await db.insert('activities', {
//       'tripId': dilijanTripId,
//       'dayNumber': 2,
//       'title': 'Այցելություն Հաղարծինի վանական համալիր',
//       'time': '10:30',
//       'location': 'Հաղարծին',
//       'notes': null,
//       'isDone': 0,
//     });
//
//     await db.insert('places', {
//       'userId': userId,
//       'name': 'Տաթևի վանք և ՏաԹևեր',
//       'countryOrCity': 'Սյունիք, Հայաստան',
//       'description': 'Աշխարհի ամենաերկար հետադարձելի ճոպանուղին',
//       'isVisited': 0,
//     });
//     await db.insert('places', {
//       'userId': userId,
//       'name': 'Կոլիզեում',
//       'countryOrCity': 'Հռոմ, Իտալիա',
//       'description': 'Այցելել վաղ առավոտյան հերթերից խուսափելու համար',
//       'isVisited': 0,
//     });
//     await db.insert('places', {
//       'userId': userId,
//       'name': 'Գառնու տաճար',
//       'countryOrCity': 'Կոտայք, Հայաստան',
//       'description': 'Հեթանոսական տաճար և Քարերի սիմֆոնիա',
//       'isVisited': 1,
//     });
//
//     await db.insert('packing_items', {
//       'tripId': dilijanTripId,
//       'title': 'Անձնագիր և վարորդական իրավունք',
//       'category': 'Փաստաթղթեր',
//       'isPacked': 1,
//     });
//     await db.insert('packing_items', {
//       'tripId': dilijanTripId,
//       'title': 'Տաք բաճկոն և հարմարավետ կոշիկներ',
//       'category': 'Հագուստ',
//       'isPacked': 1,
//     });
//     await db.insert('packing_items', {
//       'tripId': dilijanTripId,
//       'title': 'Հեռախոսի լիցքավորիչ և PowerBank',
//       'category': 'Տեխնիկա',
//       'isPacked': 0,
//     });
//     await db.insert('packing_items', {
//       'tripId': romeTripId,
//       'title': 'Անձնագիր և ավիատոմսեր',
//       'category': 'Փաստաթղթեր',
//       'isPacked': 1,
//     });
//
//     await db.insert('expenses', {
//       'tripId': dilijanTripId,
//       'title': 'Հյուրատան ամրագրում (2 գիշեր)',
//       'amount': 60000.0,
//       'category': 'Հյուրանոց',
//       'date': DateTime(2026, 6, 12).toIso8601String(),
//     });
//     await db.insert('expenses', {
//       'tripId': dilijanTripId,
//       'title': 'Վառելիք և ճանապարհածախս',
//       'amount': 15000.0,
//       'category': 'Տրանսպորտ',
//       'date': DateTime(2026, 6, 12).toIso8601String(),
//     });
//     await db.insert('expenses', {
//       'tripId': romeTripId,
//       'title': 'Ավիատոմսեր (Երևան - Հռոմ)',
//       'amount': 240000.0,
//       'category': 'Տրանսպորտ',
//       'date': DateTime(2026, 7, 20).toIso8601String(),
//     });
//   }
// }

import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  SupabaseClient get client => Supabase.instance.client;
}