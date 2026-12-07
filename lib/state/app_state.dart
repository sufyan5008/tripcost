import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/currencies.dart';
import '../models/saved_trip.dart';
import '../models/settings.dart';
import '../models/vehicle.dart';

/// Holds all app data. Everything is stored locally on the device with
/// SharedPreferences; nothing is ever sent over the network.
class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  static const _kVehicles = 'vehicles_v1';
  static const _kTrips = 'trips_v1';
  static const _kSettings = 'settings_v1';
  static const _kOnboarded = 'onboarded_v1';
  static const _kDefaultVehicle = 'default_vehicle_v1';
  static const int maxTrips = 200;

  final SharedPreferences _prefs;

  List<Vehicle> _vehicles = [];
  List<SavedTrip> _trips = [];
  AppSettings _settings = const AppSettings();
  bool _onboarded = false;
  String? _defaultVehicleId;

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  List<SavedTrip> get trips => List.unmodifiable(_trips);
  AppSettings get settings => _settings;
  bool get onboarded => _onboarded;

  Vehicle? get defaultVehicle {
    if (_vehicles.isEmpty) return null;
    return vehicleById(_defaultVehicleId) ?? _vehicles.first;
  }

  Vehicle? vehicleById(String? id) {
    if (id == null) return null;
    for (final v in _vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppState._(prefs);
    s._read();
    return s;
  }

  void _read() {
    _onboarded = _prefs.getBool(_kOnboarded) ?? false;
    _defaultVehicleId = _prefs.getString(_kDefaultVehicle);

    final settingsRaw = _prefs.getString(_kSettings);
    if (settingsRaw != null) {
      try {
        _settings = AppSettings.fromJson(jsonDecode(settingsRaw) as Map<String, dynamic>);
      } catch (_) {
        _settings = _regionDefaults();
      }
    } else {
      _settings = _regionDefaults();
    }

    _vehicles = _readList(_kVehicles, Vehicle.fromJson);
    _trips = _readList(_kTrips, SavedTrip.fromJson);
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static AppSettings _regionDefaults() {
    String locale = 'en_US';
    try {
      locale = Platform.localeName;
    } catch (_) {}
    final parts = locale.split(RegExp(r'[_-]'));
    final country = parts.length > 1 ? parts[1].split('.').first : null;
    final c = detectCurrency(locale.split('.').first);
    return AppSettings.forRegion(country, c.code, c.symbol);
  }

  Future<void> _saveVehicles() =>
      _prefs.setString(_kVehicles, jsonEncode(_vehicles.map((v) => v.toJson()).toList()));
  Future<void> _saveTrips() => _prefs.setString(_kTrips, jsonEncode(_trips.map((t) => t.toJson()).toList()));

  static String newId() {
    final r = Random();
    return '${DateTime.now().microsecondsSinceEpoch}${r.nextInt(1 << 20)}';
  }

  // ---- Onboarding ----
  Future<void> completeOnboarding() async {
    _onboarded = true;
    await _prefs.setBool(_kOnboarded, true);
    notifyListeners();
  }

  // ---- Vehicles ----
  Future<void> upsertVehicle(Vehicle v) async {
    final i = _vehicles.indexWhere((e) => e.id == v.id);
    if (i >= 0) {
      _vehicles[i] = v;
    } else {
      _vehicles.add(v);
      if (_vehicles.length == 1) await setDefaultVehicle(v.id, notify: false);
    }
    await _saveVehicles();
    notifyListeners();
  }

  Future<void> deleteVehicle(String id) async {
    _vehicles.removeWhere((v) => v.id == id);
    if (_defaultVehicleId == id) {
      _defaultVehicleId = _vehicles.isEmpty ? null : _vehicles.first.id;
      if (_defaultVehicleId == null) {
        await _prefs.remove(_kDefaultVehicle);
      } else {
        await _prefs.setString(_kDefaultVehicle, _defaultVehicleId!);
      }
    }
    await _saveVehicles();
    notifyListeners();
  }

  Future<void> setDefaultVehicle(String id, {bool notify = true}) async {
    _defaultVehicleId = id;
    await _prefs.setString(_kDefaultVehicle, id);
    if (notify) notifyListeners();
  }

  // ---- Trips ----
  Future<void> addTrip(SavedTrip t) async {
    _trips.insert(0, t);
    if (_trips.length > maxTrips) _trips = _trips.sublist(0, maxTrips);
    await _saveTrips();
    notifyListeners();
  }

  Future<void> deleteTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    await _saveTrips();
    notifyListeners();
  }

  Future<void> restoreTrip(SavedTrip t, int index) async {
    _trips.insert(index.clamp(0, _trips.length), t);
    await _saveTrips();
    notifyListeners();
  }

  Future<void> clearTrips() async {
    _trips.clear();
    await _saveTrips();
    notifyListeners();
  }

  // ---- Settings ----
  Future<void> updateSettings(AppSettings s) async {
    _settings = s;
    await _prefs.setString(_kSettings, jsonEncode(s.toJson()));
    notifyListeners();
  }

  /// Wipes every piece of stored data and returns to onboarding.
  Future<void> deleteAllData() async {
    await _prefs.clear();
    _vehicles = [];
    _trips = [];
    _defaultVehicleId = null;
    _onboarded = false;
    _settings = _regionDefaults();
    notifyListeners();
  }
}

/// Makes [AppState] available to the widget tree and rebuilds dependents.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Access without subscribing to rebuilds (for callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
