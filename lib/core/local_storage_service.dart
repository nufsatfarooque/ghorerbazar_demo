import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sembast_web/sembast_web.dart';

/// Local storage service using Sembast for caching
class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  static LocalStorageService get instance => _instance;
  
  LocalStorageService._internal();
  
  Database? _database;
  
  // Store names
  static const String productsStore = 'products';
  static const String cartsStore = 'carts';
  static const String userStore = 'user';
  static const String ordersStore = 'orders';
  
  /// Initialize the database
  Future<void> init() async {
    if (_database != null) return;
    
    try {
      if (kIsWeb) {
        // Use web database for web platform
        final dbFactory = databaseFactoryWeb;
        _database = await dbFactory.openDatabase('ecommerce.db');
      } else {
        // Use IO database for mobile/desktop
        final appDir = await getApplicationDocumentsDirectory();
        await appDir.create(recursive: true);
        final dbPath = join(appDir.path, 'ecommerce.db');
        _database = await databaseFactoryIo.openDatabase(dbPath);
      }
    } catch (e) {
      print('Error initializing database: $e');
      // Create an in-memory database as fallback
      _database = await databaseFactoryMemory.openDatabase('ecommerce.db');
    }
  }
  
  Database get database {
    if (_database == null) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _database!;
  }
  
  /// Save data to a specific store
  Future<void> saveData(String storeName, String key, Map<String, dynamic> data) async {
    try {
      final store = stringMapStoreFactory.store(storeName);
      await store.record(key).put(database, data);
    } catch (e) {
      print('Error saving data: $e');
    }
  }
  
  /// Get data from a specific store
  Future<Map<String, dynamic>?> getData(String storeName, String key) async {
    try {
      final store = stringMapStoreFactory.store(storeName);
      return await store.record(key).get(database);
    } catch (e) {
      print('Error getting data: $e');
      return null;
    }
  }
  
  /// Save list of items
  Future<void> saveList(String storeName, List<Map<String, dynamic>> items) async {
    try {
      final store = stringMapStoreFactory.store(storeName);
      await store.drop(database);
      
      for (var i = 0; i < items.length; i++) {
        await store.record(i.toString()).put(database, items[i]);
      }
    } catch (e) {
      print('Error saving list: $e');
    }
  }
  
  /// Get list of items
  Future<List<Map<String, dynamic>>> getList(String storeName) async {
    try {
      final store = stringMapStoreFactory.store(storeName);
      final records = await store.find(database);
      return records.map((snapshot) => snapshot.value).toList();
    } catch (e) {
      print('Error getting list: $e');
      return [];
    }
  }
  
  /// Delete data from a specific store
  Future<void> deleteData(String storeName, String key) async {
    try {
      final store = stringMapStoreFactory.store(storeName);
      await store.record(key).delete(database);
    } catch (e) {
      print('Error deleting data: $e');
    }
  }
  
  /// Clear all data from a store
  Future<void> clearStore(String storeName) async {
    try {
      final store = stringMapStoreFactory.store(storeName);
      await store.drop(database);
    } catch (e) {
      print('Error clearing store: $e');
    }
  }
  
  /// Clear all data
  Future<void> clearAll() async {
    try {
      await _database?.close();
      
      if (kIsWeb) {
        final dbFactory = databaseFactoryWeb;
        await dbFactory.deleteDatabase('ecommerce.db');
        _database = await dbFactory.openDatabase('ecommerce.db');
      } else {
        final appDir = await getApplicationDocumentsDirectory();
        final dbPath = join(appDir.path, 'ecommerce.db');
        await databaseFactoryIo.deleteDatabase(dbPath);
        _database = await databaseFactoryIo.openDatabase(dbPath);
      }
    } catch (e) {
      print('Error clearing all data: $e');
      await init();
    }
  }
}