// lib/app/services/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  final _box = Hive.box('app');

  bool isFirstLaunch() => _box.get('isFirstLaunch', defaultValue: true);

  void setFirstLaunchFalse() => _box.put('isFirstLaunch', false);
}
