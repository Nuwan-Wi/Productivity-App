part of 'sync_data.dart';

SyncData _$SyncDataFromJson(Map<String, dynamic> json) => SyncData(
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      deviceId: json['deviceId'] as String,
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      wishlist: (json['wishlist'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      grocery: (json['grocery'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      expenses: (json['expenses'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      settings: json['settings'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$SyncDataToJson(SyncData instance) => <String, dynamic>{
      'lastUpdated': instance.lastUpdated.toIso8601String(),
      'deviceId': instance.deviceId,
      'tasks': instance.tasks,
      'wishlist': instance.wishlist,
      'grocery': instance.grocery,
      'settings': instance.settings,
    };