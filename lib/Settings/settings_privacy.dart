import 'package:flutter/material.dart';
import '../Design/app_colors.dart';

class SettingsPrivacy extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Politique de confidentialité',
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
                    'Utilisation des données :'
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                    'Le recueil et l\'utilisation de toutes vos données (position, notifications, favoris) n\'est faite que dans le cadre d\'un usage purement professionnel. Nous vous garantissons l’absence de la collecte de vos données à d\'autres fins que l’utilisation de notre application.',
                  textAlign: TextAlign.justify,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}