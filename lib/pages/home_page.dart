import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uniqlo_wake_up/app_provider.dart';
import 'package:uniqlo_wake_up/utils/api.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 48,
        children: [
          LiveClock(),
          WeatherImage(),
          Column(
            children: [
              Text(
                appProvider.locationString!.replaceAll(' ', ', ').toUpperCase(),
                style: textTheme.titleSmall,
              ),
              Text(
                '${appProvider.weatherData!.maxTemp}°/${appProvider.weatherData!.minTemp}°',
                style: textTheme.titleSmall,
              ),
              // TODO snooze and stop buttons for when an alarm is happening.
            ],
          ),
        ],
      ),
    );
  }
}

class WeatherImage extends StatelessWidget {
  const WeatherImage({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    const assetMap = {
      WeatherType.cloudy: 'images/batch_cloudy.svg',
      WeatherType.foggy: 'images/batch_foggy.svg', // TODO doesnt exist yet
      WeatherType.partlyCloudy: 'images/batch_partly cloudy.svg',
      WeatherType.rainy: 'images/batch_rainy.svg',
      WeatherType.snowy: 'images/batch_snowy.svg',
      WeatherType.sunny: 'images/batch_sunny.svg',
      WeatherType.stormy: 'images/batch_sstormy.svg',
    };
    String? assetName = assetMap[appProvider.weatherData!.weatherType];
    assetName ??= 'images/batch_unknown'; // TODO doesnt exist yet
    // TODO handle unknown weather in general...
    return SvgPicture.asset(
      assetName,
      semanticsLabel: 'Weather Icon',
      width: 164,
      height: 164,
    );
  }
}

class LiveClock extends StatelessWidget {
  const LiveClock({super.key});

  static const double hourMinuteGap = 16;
  static const double minuteAmPmGap = 6;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final clockStyle = textTheme.titleLarge;
    final amPmStyle = textTheme.titleSmall;

    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final now = DateTime.now();
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(DateFormat('hh').format(now), style: clockStyle),
            const SizedBox(width: hourMinuteGap),
            Text(DateFormat('mm').format(now), style: clockStyle),
            const SizedBox(width: minuteAmPmGap),
            Text(DateFormat('a').format(now), style: amPmStyle),
          ],
        );
      },
    );
  }
}
