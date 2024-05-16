import 'package:app_jpo_orleans/Settings/settings_about.dart';
import 'package:app_jpo_orleans/Settings/settings_logiciel.dart';
import 'package:app_jpo_orleans/Settings/settings_privacy.dart';
import 'package:flutter/material.dart';
import 'package:settings_ui/settings_ui.dart';
import '../Design/app_colors.dart';

class SettingsMain extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Réglages',
          style: TextStyle(color: AppColors.bleuOrleans),
        ),
        iconTheme: const IconThemeData(color: AppColors.bleuOrleans),
      ),

      body: SettingsList(
        sections: [
          SettingsSection(
            title: Text('Général',
              style: TextStyle(color: AppColors.bleuOrleans),
            ),
            tiles: <SettingsTile>[

              // Section Confidentialité des données
              SettingsTile.navigation(
                leading: Icon(Icons.privacy_tip, color: AppColors.bleuOrleans),
                title: Text('Politique de confidentialité',
                  style: TextStyle(color: AppColors.bleuOrleans),
                ),
                onPressed: (BuildContext context) {
                  // Rediriger vers la page des Settings
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsPrivacy()));
                },
                  trailing: const Icon(Icons.keyboard_arrow_right, color: AppColors.bleuOrleans)
              ),

              // Section A propos
              SettingsTile.navigation(
                leading: Icon(Icons.info, color: AppColors.bleuOrleans),
                title: Text('A propos',
                    style: TextStyle(color: AppColors.bleuOrleans)
                ),
                onPressed: (BuildContext context) {
                  // Rediriger vers la page des Settings
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsAbout()));
                },
                  trailing: const Icon(Icons.keyboard_arrow_right, color: AppColors.bleuOrleans)
              ),

              // Section Logiciel
              SettingsTile.navigation(
                leading: Icon(Icons.app_settings_alt, color: AppColors.bleuOrleans),
                title: Text('Logiciel',
                    style: TextStyle(color: AppColors.bleuOrleans),
                ),
                onPressed: (BuildContext context) {
                  // Rediriger vers la page des Settings
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsLogiciel()));
                },
                  trailing: const Icon(Icons.keyboard_arrow_right, color: AppColors.bleuOrleans)
              ),
            ],
          ),
        ],
      ),
    );
  }
}