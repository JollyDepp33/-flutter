import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'db_provider.dart';
import 'imt_record.dart';

class ImtStorage {
  static const _lastKey = 'imt_last_calculation';

  Future<void> saveHistory(ImtRecord record) async {
    await DBProvider.db.addCalculation(record);
  }

  Future<List<ImtRecord>> loadHistory() {
    return DBProvider.db.getAllCalculations();
  }

  Future<void> saveLast(ImtRecord record) async {
    final prefs = await SharedPreferences.getInstance();

    final success = await prefs.setString(
      _lastKey,
      jsonEncode(record.toMap()),
    );

    if (!success) {
      throw StateError('Не удалось сохранить расчёт');
    }
  }

  Future<ImtRecord?> loadLast() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_lastKey);

    if (raw == null) return null;

    return ImtRecord.fromMap(
      Map<String, Object?>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> clearLast() async {
    final prefs = await SharedPreferences.getInstance();

    final success = await prefs.remove(_lastKey);

    if (!success) {
      throw StateError('Не удалось очистить расчёт');
    }
  }
}