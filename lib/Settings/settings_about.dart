import 'package:flutter/material.dart';
import '../Design/app_colors.dart';

class SettingsAbout extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'A propos',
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
                    'Cette application a été réalisée par des étudiants dans le cadre de leurs études au sein du Master Informatique de l’Université d’Orléans.',
                    textAlign: TextAlign.justify,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                      'Le professeur encadrant, en charge de la supervision du projet, est le Docteur Ali ED-DBALI.',
                    textAlign: TextAlign.justify,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'L’application a été développée par : \n'
                        '• Corentin MANCHET \n'
                        '• Corentin RIO \n'
                        '• Bilal ESSALAK ELOURRAK \n'
                        '• Redwan OMAR \n'
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}