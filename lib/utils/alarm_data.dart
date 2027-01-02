import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:alarm/alarm.dart';
import 'package:alarm/model/alarm_settings.dart';
import 'package:alarm/model/notification_settings.dart';
import 'package:alarm/model/volume_settings.dart';
import 'package:uniqlo_wake_up/utils/api.dart';
import 'package:uniqlo_wake_up/utils/music_player.dart';

class AlarmData {
  // TODO - save weather data?
  String? filename;
  late bool isStale;
  List<String>? days; // TODO remove this. each alarm will be one day.
  late DateTime time;
  late String id;

  AlarmData({
    this.filename,
    required this.isStale,
    this.days,
    required this.time,
    this.id = 'newAlarm',
  });

  AlarmData.fromJson(String jsonData) {
    final parsed = JsonDecoder().convert(jsonData) as Map<String, dynamic>;
    filename = parsed['filename'] as String?;
    isStale = (parsed['isStale'] as bool?) ?? true;
    days = parsed['days'] as List<String>?;
    time = DateTime.parse(parsed['time'])!;
    id = parsed['id'];
  }

  // TODO background process to handle AlarmDropped! important!
  // TODO also make clear about do not distrub and sleep mode not giving sound!
  // TODO - look at using alarmkit for ios?

  // TODO use filename of this object
  Future<void> writeSystemAlarm({
    required WeatherType weather,
    required DateTime time,
    required Directory direc,
  }) async {
    // TODO will need to get forecast weather data if its not in the app_provider...
    Uint8List alarmData = await makeAlarmWav(weather, time);
    // but should get list of forecast weather data on load...
    // TODO restrict alarm setting to only be as far as we have in the forecast!
    // that seems like an ok situation for repeating alarms...
    // generate alarm
    String filename = '${direc.path}/${time.toString()}.wav';
    final file = File(filename);

    // 3. Write the string (or use writeAsBytes for binary files)
    file.writeAsBytes(alarmData);

    // set alarm
    final alarmSettings = AlarmSettings(
      id: int.parse(
        id,
      ), // you dont have to track these or worry about collision with OS alarms
      dateTime: time,
      assetAudioPath: filename,
      loopAudio: true,
      vibrate: true,
      warningNotificationOnKill:
          Platform.isIOS, // TODO notify user they cant close the app..
      androidFullScreenIntent: true,
      volumeSettings: VolumeSettings.fixed(volume: 0.8, volumeEnforced: true),
      notificationSettings: const NotificationSettings(
        title: 'Hello',
        body: 'Hello',
        stopButton: 'Stop the alarm',
        icon: 'notification_icon',
        iconColor: Color(0xff862778), // TODO idk
      ),
    );
    await Alarm.set(alarmSettings: alarmSettings);
  }

  // TODO maybe its worth having a function to check if there are any alarms
  // that dont have a filename yet, and to set them if we can...

  Future<void> saveToJson(File jsonFile) async {
    // read json and check if id is present in all the objects
    String? data;
    if (await jsonFile.exists()) {
      data = await jsonFile.readAsString();
    }

    bool foundInFile = false;
    String latestId = '0';
    if (data != null) {
      final parsed = JsonDecoder().convert(data) as Map<String, dynamic>;
      List<Map<String, dynamic>> alarms =
          parsed['alarms'] as List<Map<String, dynamic>>;

      for (Map<String, dynamic> alarm in alarms) {
        // TODO if we hit this path, it means something about the alarm has updated,
        // so we probably want to also regenerate the audio
        // TODO as it stands this is very poorly designed and thought through as a class
        // TODO - maybe no editing alarms - only deletion..
        // well, this pathway can come if we are adding the file later, which may
        // happen due to it being outside of forecast scope...
        if (alarm['id'] != null && alarm['id'] == id) {
          alarm['filename'] = filename;
          alarm['isStale'] = isStale;
          alarm['days'] = days;
          alarm['time'] = time.toString();
          foundInFile = true;
        }
        latestId = alarm['id'];
      }
      if (!foundInFile) {
        alarms.add({
          'id': (int.parse(latestId) + 1).toString(),
          'filename': filename,
          'isStale': isStale,
          'days': days,
          'time': time.toString(),
        });
      }
      final writeData = JsonEncoder().convert({'alarms': alarms});
      await jsonFile.writeAsString(writeData);
    } else {
      final writeData = JsonEncoder().convert({
        'alarms': [
          {
            'id': (int.parse(latestId) + 1).toString(),
            'filename': filename,
            'isStale': isStale,
            'days': days,
            'time': time.toString(),
          },
        ],
      });
      await jsonFile.writeAsString(writeData);
    }
  }

  // TODO we should probably make updates to  the alarms list generic to reduce duploication
  Future<void> deleteAlarm(File jsonFile) async {
    // delete system alarm
    await Alarm.stop(int.parse(id));
    // clean json and update ids
    // read json and check if id is present in all the objects
    String? data;
    if (await jsonFile.exists()) {
      data = await jsonFile.readAsString();
    }

    bool foundInFile = false;
    if (data != null) {
      final parsed = JsonDecoder().convert(data) as Map<String, dynamic>;
      List<Map<String, dynamic>> alarms =
          parsed['alarms'] as List<Map<String, dynamic>>;
      Map<String, dynamic>? alarmToRemove;
      int idToUpdate;
      for (Map<String, dynamic> alarm in alarms) {
        if (alarm['id'] != null && alarm['id'] == id) {
          alarmToRemove = alarm;
          idToUpdate = int.parse(alarm['id']);
          foundInFile = true;
          continue;
        }
        if (foundInFile) {
          // TODO cannot update ids as they are hard set by the system alarm thing...
          // HMMM need to figure out how to deal with ids properly.
      }
     if (alarmToRemove != null) {
       alarms.remove(alarmToRemove);
     }
      final writeData = JsonEncoder().convert({'alarms': alarms});
      await jsonFile.writeAsString(writeData);
    }
    }
  }
}
