import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uniqlo_wake_up/app_provider.dart';

class FirstStartupPage extends StatefulWidget {
  const FirstStartupPage({super.key});

  @override
  State<FirstStartupPage> createState() => _FirstStartupPageState();
}

class _FirstStartupPageState extends State<FirstStartupPage> {
  bool isLoading = false;
  String? userString;
  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        spacing: 32,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Welcome to UNIQLO Wake Up. To get started, we require a location for weather data. This location will not be stored or used anywhere.',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall,
          ),
          // TODO show a different button for if the location is turned off.
          TextButton(
            child: Text(
              'ALLOW LOCATION PERMISSION',
              style: textTheme.labelMedium,
              textAlign: TextAlign.center,
            ),
            onPressed: () async {
              // TODO something for isloading
              setState(() {
                isLoading = true;
              });
              await appProvider.geoService!.tryToAskForPermission();
              if (appProvider.geoService!.isConfigured) {
                // rerun init, which should set the location data and then change the page.
                await appProvider.init();
                setState(() {
                  isLoading = false;
                });
              }
            },
          ),
          Text(
            'Otherwise, if you would rather not give access to your location data, please input a location in the form of Suburb, City below. This can be changed later in settings',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall,
          ),
          TextField(
            style: textTheme.bodyLarge,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(hintText: 'Suburb, City'),
            onChanged: (value) => userString = value.trim(),
          ),
          TextButton(
            child: Text('SUBMIT LOCATION', style: textTheme.labelMedium),
            onPressed: () async {
              if (userString != null) {
                setState(() {
                  isLoading = true;
                });
                // TODO something if its null
                await appProvider.noLocationInit(userString!);
                setState(() {
                  isLoading = false;
                });
              }
            },
          ),
        ],
      ),
    );
  }
}
