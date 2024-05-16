import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../Design/app_colors.dart';

class SettingsLogiciel extends StatefulWidget {
  const SettingsLogiciel({super.key});

  @override
  State<SettingsLogiciel> createState() => SettingsLogicielState();
}

class SettingsLogicielState extends State<SettingsLogiciel> {

  PackageInfo _packageInfo = PackageInfo(
    appName: 'Unknown',
    packageName: 'Unknown',
    version: 'Unknown',
    buildNumber: 'Unknown',
    buildSignature: 'Unknown',
    installerStore: 'Unknown',
  );

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
      print('info : $info');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Logiciel',
          style: TextStyle(color: AppColors.bleuOrleans),
        ),
        iconTheme: const IconThemeData(color: AppColors.bleuOrleans),
      ),

      body: Card(
        margin: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                    'Version : ${_packageInfo.version}'
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                    'Langue(s) : Français'
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                    'Année : ${DateTime.now().year}'
                ),
              ),

              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Icon(IconData(0xe198, fontFamily: 'MaterialIcons')),
                      SizedBox(width: 5),
                      Text('Université Orléans'),
                    ],
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }
}