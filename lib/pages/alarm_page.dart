import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uniqlo_wake_up/app_provider.dart';
import 'package:uniqlo_wake_up/utils/style.dart';

class AlarmPage extends StatefulWidget {
  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage> {
  bool _isAddingAlarm = false;
  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 36,
        children: [
          AppBar(
            elevation: 2,
            shadowColor: Style().secondaryColor,
            surfaceTintColor: Colors.transparent,
            backgroundColor: Style().todaysColor,
            leadingWidth: 96,
            centerTitle: true,
            leading: Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Style().secondaryColor,
                ),
                onPressed: () => {},
                child: Text(
                  'EDIT',
                  style: textTheme.titleSmall!.copyWith(fontSize: 18),
                ),
              ),
            ),
            title: Text('ALARM', style: textTheme.titleMedium),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 16, bottom: 8),
                child: IconButton(
                  iconSize: 24,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.all(
                        Radius.circular(4),
                      ),
                    ),
                  ),
                  color: Colors.white,
                  onPressed: () => {},
                  icon: Icon(Icons.add, color: Style().todaysColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
