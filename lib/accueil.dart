import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/Settings/settings_main.dart';
import 'package:app_jpo_orleans/searchpage.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';

import 'Design/app_colors.dart';
import 'Design/carousel_composant.dart';
import 'Design/carousel_event.dart';

class AccueilScreen extends StatefulWidget { // page d'accueil
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  const AccueilScreen({super.key, required this.jsonData});

  @override
  _AccueilScreenState createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {

  // Fonction pour se rendre sur la page SearchPage
  void _navigateToSearchPage(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => Searchpage(jsonData: widget.jsonData,)));
  }

  @override
  Widget build(BuildContext context) {
    List<ComposanteModel> composants = UtilsFunctions.parseListOfComposants(widget.jsonData); // Récupérer les composants du JSON
    List<EventModel> events = UtilsFunctions.parseListOfEvents(widget.jsonData); // Récupérer les événements du JSON
    // Obtenir les dimensions de l'écran
    final Size screenSize = MediaQuery.of(context).size;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
          
            // Les enfants qui composent la page d'accueil
            children: <Widget>[
          
              // 1er enfant : Container avec le logo de l'université
              Container(
                height: 140,
                width: double.maxFinite, // Prend toute la largeur de l'écran
                padding: const EdgeInsets.all(8.0),
                margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 50.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                        'assets/images/logo_univ_orleans.png',
                      fit: BoxFit.fill,
                    ),
                    Positioned(
                      top : screenSize.height * 0.02, // 2% du haut de l'écran
                      right : screenSize.width * 0.02, // 2% de la droite de l'écran
                      child: IconButton(
                        onPressed: () {
                          // Rediriger vers la page des Settings
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsMain()));
                        },
                        icon: Icon(
                            Icons.settings,
                            color: AppColors.bleuOrleans,
                            size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          
          
              // 2e enfant : Container avec le carousel des Evenements Favoris
              Container(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: const Text(
                        'Mes événements favoris',
                        style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
                      ),
                    ),
          
                    const SizedBox(height: 10.0),
          
                    // Appel de la classe CarouselEvent pour afficher le carousel des favoris
                    CarouselEvent(events: events, isFavorite: true, jsonData: widget.jsonData),
          
                  ],
                ),
              ),
          
          
              // 3e enfant : Carousel des Composants
              CarouselComposant(composants: composants, jsonData: widget.jsonData),
          
          
              // 4e enfant : la SearchBar
              Container(
                  width: double.maxFinite, height: 60,
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(10),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Se rendre sur la page SearchPage
                      _navigateToSearchPage(context);
                    },
                    icon: const Icon(Icons.search, color: AppColors.bleuOrleans,),
                    label: const Text('Rechercher...',
                        style: TextStyle(color: AppColors.bleuOrleans)),
                  )
              ),

            ],
          ),
        )
      ),
    );
  }
}