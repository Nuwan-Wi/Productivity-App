import 'package:json_annotation/json_annotation.dart';

part 'sync_data.g.dart';

@JsonSerializable(explicitToJson: true)
class SyncData {
  final DateTime lastUpdated;
  final String deviceId;
  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> wishlist;
  final List<Map<String, dynamic>> grocery;
  final List<Map<String, dynamic>> expenses;
  final Map<String, dynamic> settings;

  SyncData({
    required this.lastUpdated,
    required this.deviceId,
    required this.tasks,
    required this.wishlist,
    required this.grocery,
    required this.expenses,
    required this.settings,
  });

  factory SyncData.fromJson(Map<String, dynamic> json)
      => _$SyncDataFromJson(json);

  Map<String, dynamic> toJson()
      => _$SyncDataToJson(this);

  SyncData copyWith({
    DateTime? lastUpdated,
    String? deviceId,
    List<Map<String, dynamic>>? tasks,
    List<Map<String, dynamic>>? wishlist,
    List<Map<String, dynamic>>? grocery,
    List<Map<String, dynamic>>? expenses,
    Map<String, dynamic>? settings,
  }) {
    return SyncData(
      lastUpdated: lastUpdated ?? this.lastUpdated,
      deviceId: deviceId ?? this.deviceId,
      tasks: tasks ?? this.tasks,
      wishlist: wishlist ?? this.wishlist,
      grocery: grocery ?? this.grocery,
      expenses: expenses ?? this.expenses,
      settings: settings ?? this.settings,
    );
  }
}
