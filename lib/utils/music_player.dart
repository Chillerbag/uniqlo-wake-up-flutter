import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:uniqlo_wake_up/utils/api.dart';

// TODO this isnt const due to chunksizes etc. Fix!
class WavMetadata {
  final String chunkId;
  int chunkSize;
  final String fmt;
  final String subChunk1Id;
  final int subChunk1Size;
  final int audioFormat;
  final int numChannels;
  final int sampleRate;
  final int byteRate;
  final int blockAlign;
  final int bitsPerSample;
  int dataOffset;
  Uint8List data;

  WavMetadata(
    this.chunkId,
    this.chunkSize,
    this.fmt,
    this.subChunk1Id,
    this.subChunk1Size,
    this.audioFormat,
    this.numChannels,
    this.sampleRate,
    this.byteRate,
    this.blockAlign,
    this.bitsPerSample,
    this.dataOffset,
    this.data,
  );
}

Future<void> makeAlarmWav(WeatherType weatherType) async {
  var time = DateTime.now();

  int hour = time.hour > 12 ? time.hour - 12 : time.hour; // conv this to 12 hr
  bool isPm = time.hour >= 12;
  String hoursString = hour < 10 ? '0${hour.toString()}' : hour.toString();

  int min = time.minute;
  String minString = min < 10 ? '0${min.toString()}' : min.toString();

  int day = time.weekday == 7 ? 0 : time.weekday - 1; // 1 - 7 in dart

  String weatherString = getFileStringForWeather(weatherType);

  final weatherAnnounceFile = File('audio/voc_en_weather_$weatherString.wav');
  Uint8List weatherAnnounceBytes = await weatherAnnounceFile.readAsBytes();

  final weatherMusicFile = File('audio/music_$weatherString.wav');
  Uint8List weatherMusicBytes = await weatherMusicFile.readAsBytes();

  final itsFile = File('audio/voc_en_its.wav');
  Uint8List itsBytes = await itsFile.readAsBytes();

  final hourFile = File('audio/voc_en_hour_$hoursString.wav');
  Uint8List hourBytes = await hourFile.readAsBytes();

  final minFile = File('audio/voc_en_min_$minString.wav');
  Uint8List minBytes = await minFile.readAsBytes();

  final ampPmFile = File('audio/voc_en_ampm_${isPm ? 1 : 0}.wav');
  Uint8List amPmBytes = await ampPmFile.readAsBytes();

  final greetFile = File('audio/voc_en_greet_${isPm ? 1 : 0}.wav');
  Uint8List greetBytes = await greetFile.readAsBytes();

  final dayFile = File('audio/voc_en_week_$day.wav');
  Uint8List dayBytes = await dayFile.readAsBytes();

  WavMetadata hourData = getWavMetadata(hourBytes, false);
  trimAudioClip(clip: hourData, bytesToClip: 70000, end: true);
  fadeAudioModifer(clip: hourData, samplesToRamp: 440);
  fadeAudioModifer(clip: hourData, samplesToRamp: 440, rampingUp: false);
  WavMetadata itsData = getWavMetadata(itsBytes, false);
  fadeAudioModifer(clip: itsData, samplesToRamp: 440);
  fadeAudioModifer(clip: itsData, samplesToRamp: 440, rampingUp: false);
  WavMetadata minData = getWavMetadata(minBytes, false);
  trimAudioClip(clip: minData, bytesToClip: 30000, end: true);
  fadeAudioModifer(clip: minData, samplesToRamp: 440);
  fadeAudioModifer(clip: minData, samplesToRamp: 440, rampingUp: false);
  WavMetadata amPmData = getWavMetadata(amPmBytes, false);
  fadeAudioModifer(clip: amPmData, samplesToRamp: 880);
  fadeAudioModifer(clip: amPmData, samplesToRamp: 880, rampingUp: false);
  WavMetadata dayData = getWavMetadata(dayBytes, false);
  fadeAudioModifer(clip: dayData, samplesToRamp: 880);
  fadeAudioModifer(clip: dayData, samplesToRamp: 880, rampingUp: false);
  WavMetadata greetData = getWavMetadata(greetBytes, false);
  trimAudioClip(clip: greetData, bytesToClip: 100000, end: true);
  fadeAudioModifer(clip: greetData, samplesToRamp: 440);
  fadeAudioModifer(clip: greetData, samplesToRamp: 440, rampingUp: false);
  WavMetadata weatherMusicData = getWavMetadata(weatherMusicBytes, true);
  fadeAudioModifer(clip: weatherMusicData, samplesToRamp: 440);
  WavMetadata weatherAnnounceData = getWavMetadata(
    weatherAnnounceBytes,
    false,
  ); // TODO - if weather is unknownm dont use this.
  fadeAudioModifer(clip: weatherAnnounceData, samplesToRamp: 440);
  fadeAudioModifer(
    clip: weatherAnnounceData,
    samplesToRamp: 440,
    rampingUp: false,
  );
  var announceWav = assembleAnnounceWav(greetBytes, greetData, [
    itsData,
    hourData,
    minData,
    amPmData,
    dayData,
    weatherAnnounceData,
  ]);
  var musicTrackAdded = addMusicTrack(
    announceWav: announceWav,
    musicTrack: weatherMusicData,
  );
  print('debugging final track:');
  final finalMeta = getWavMetadata(musicTrackAdded, true);
  final file = File('announce_test.wav');
  await file.writeAsBytes(musicTrackAdded);
}

Uint8List assembleAnnounceWav(
  Uint8List base,
  WavMetadata baseMetadata,
  List<WavMetadata> metaData,
) {
  final builder = BytesBuilder(copy: false);
  builder.add(baseMetadata.data);
  for (final meta in metaData) {
    builder.add(meta.data);
  }
  final pcm = builder.takeBytes();

  // up to data
  final header = base.sublist(0, baseMetadata.dataOffset);

  final out = Uint8List(header.length + pcm.length);
  out.setRange(0, header.length, header);
  out.setRange(header.length, out.length, pcm);

  // Patch sizes using a view over `out` (sublistView of a sublist would be a copy).
  final bd = ByteData.sublistView(out);
  bd.setUint32(4, out.length - 8, Endian.little); // RIFF chunk size
  bd.setUint32(
    baseMetadata.dataOffset - 4,
    pcm.length,
    Endian.little,
  ); // data chunk size

  return out;
}

Uint8List addMusicTrack({
  required Uint8List announceWav,
  required WavMetadata musicTrack,
}) {
  // use announceWav as the base.
  final chunkSize = ByteData.sublistView(announceWav.sublist(4, 8))
      .getInt32(0, Endian.little);
  var dataVals = getWavData(announceWav, chunkSize);

  // one sample is 16 bit
  Int16List announceData = announceWav
      .sublist(dataVals.offset)
      .buffer
      .asInt16List();
  final musicTrackData16 = ByteData.sublistView(musicTrack.data).buffer
      .asInt16List();
  for (int i = 0; i < announceData.length; i++) {
    musicTrackData16[i] = musicTrackData16[i] + announceData[i];
  }
  // BUG? could be -1 here
  final result = Uint8List(dataVals.offset + musicTrack.data.length);
  result.setRange(0, dataVals.offset, announceWav.sublist(0, dataVals.offset));
  result.setRange(dataVals.offset, result.length, musicTrack.data);

  final bd = ByteData.sublistView(result);

  bd.setUint32(4, musicTrack.chunkSize, Endian.little);
  bd.setUint32(dataVals.offset - 4, musicTrack.data.length, Endian.little);
  return result;
}

WavMetadata getWavMetadata(Uint8List bytes, bool debugPrint) {
  // start reading file. Update data as we go along.
  String chunkId = utf8.decode(bytes.sublist(0, 4));
  int chunkSize = ByteData.sublistView(bytes.sublist(4, 8))
      .getInt32(0, Endian.little); // NEED TO UPDATE THIS!
  String fmt = utf8.decode(bytes.sublist(8, 12));
  String subChunk1Id = utf8.decode(bytes.sublist(12, 16));
  int subChunk1Size = ByteData.sublistView(bytes.sublist(16, 20))
      .getInt32(0, Endian.little);
  int audioFormat = ByteData.sublistView(bytes.sublist(20, 22))
      .getInt16(0, Endian.little);
  int numChannels = ByteData.sublistView(bytes.sublist(22, 24))
      .getInt16(0, Endian.little);
  int sampleRate = ByteData.sublistView(bytes.sublist(24, 28))
      .getInt32(0, Endian.little);
  int byteRate = ByteData.sublistView(bytes.sublist(28, 32))
      .getInt32(0, Endian.little);
  int blockAlign = ByteData.sublistView(bytes.sublist(32, 34))
      .getInt16(0, Endian.little);
  int bitsPerSample = ByteData.sublistView(bytes.sublist(34, 36))
      .getInt16(0, Endian.little);
  var dataVals = getWavData(bytes, chunkSize);

  if (debugPrint) {
    print(chunkId); // RIFF
    print(chunkSize); // in bytes
    print(fmt); // fmt
    print(subChunk1Id); // RIFF
    print(subChunk1Size); // in bytes
    print(audioFormat); // 1 = pcm
    print(numChannels); // 1 = mono?
    print(sampleRate); // 44100 hz
    print(byteRate); // 88200
    print(blockAlign); // 2 bytes - represents size of one sample - 4 = 16 bit stereo (2 cuz channel)
    print(bitsPerSample); // 16 bit = 2 bytes
    print('Data offset: ${dataVals.offset}');
    print('Data size: ${dataVals.size}');
  }

  return WavMetadata(
    chunkId,
    chunkSize,
    fmt,
    subChunk1Id,
    subChunk1Size,
    audioFormat,
    numChannels,
    sampleRate,
    byteRate,
    blockAlign,
    bitsPerSample,
    dataVals.offset,
    dataVals.data,
  );
}

void trimAudioClip({
  required WavMetadata clip,
  required int bytesToClip,
  required bool end,
}) {
  final builder = BytesBuilder(copy: false);
  if (end) {
    builder.add(clip.data.sublist(0, clip.data.length - bytesToClip));
    clip.data = builder.takeBytes();
  } else {
    builder.add(clip.data.sublist(bytesToClip, clip.data.length));
  }
}

// modifies the buffer in place... should return a buffer?
// is it 8 bits in either channel ?
// does every second index represent each channel?
// guess it doesnt if theyre mono.
// clouds moving shader...
// shifts blue where less thick,
// curves are sharper toward end ?
void fadeAudioModifer({
  required WavMetadata clip,
  required int samplesToRamp,
  bool rampingUp = true,
}) {
  // not unsigned since wav data has negatives
  Int16List soundList = ByteData.sublistView(clip.data).buffer.asInt16List();
  // if not ramping up, i = size - bytesToramp - 1 to start i guess.
  if (!rampingUp) {
    final int start = soundList.length - samplesToRamp;
    for (int i = start; i < soundList.length; i++) {
      final int remaining = soundList.length - i;
      final int ramp = (remaining << 15) ~/ samplesToRamp;
      soundList[i] = (soundList[i] * ramp) >> 15;
    }
  } else {
    for (int i = 0; i < samplesToRamp; i++) {
      int ramp = (i << 15) ~/ samplesToRamp;
      soundList[i] = (soundList[i] * ramp) >> 15;
    }
  }
}

({int offset, int size, Uint8List data}) getWavData(
  Uint8List bytes,
  int chunkSize,
) {
  String subChunk2Id = utf8.decode(bytes.sublist(36, 40));
  int subChunk2Size = ByteData.sublistView(bytes.sublist(40, 44))
      .getInt32(0, Endian.little);

  String metaId = subChunk2Id;
  int offset = 44;
  int size = subChunk2Size;
  // skip ffpmeg meta or other meta.
  if (metaId != 'data') {
    while (metaId != 'data') {
      if (offset + size >= chunkSize + 4) {
        print('fuck');
        break;
      }
      offset = offset + size;
      metaId = utf8.decode(bytes.sublist(offset, offset + 4));
      size = ByteData.sublistView(bytes.sublist(offset + 4, offset + 8))
          .getInt32(0, Endian.little);
    }
  }
  // TODO make sure no tags after data for appending! or just append to data section
  return (
    offset: offset + 8,
    size: size,
    data: bytes.sublist(offset, offset + size),
  );
}

Future<void> main() async {
  Api api = Api(curLatitude: null, curLongitude: null);
  var place = await api.getCoordsFromString('Brunswick, Melbourne');
  api.curLongitude = place!.$2;
  api.curLatitude = place.$1;
  var weather = await api.getWeather();
  print(weather!.weatherType);

  // get weatherdata

  await makeAlarmWav(WeatherType.rainy);
}
