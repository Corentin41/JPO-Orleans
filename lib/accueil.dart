import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:flutter/material.dart';

import 'Design/carousel_composant.dart';

class AccueilScreen extends StatefulWidget { // page d'accueil
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  const AccueilScreen({super.key, required this.jsonData});

  @override
  _AccueilScreenState createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          // Les enfants qui composent la page d'accueil
          children: <Widget>[

            // Container avec le logo de l'université
            Container(
              height: 130,
              width: double.maxFinite, // Prend toute la largeur de l'écran
              padding: const EdgeInsets.all(8.0),
              margin:
                  const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
              child: Image.asset('assets/images/logo_univ_orleans.png'),
            ),

            // TODO: Ajouter le carousel des favoris ici

            // Premier enfant : le carousel des composants
            // On vérifie si les données sont chargées et ne sont pa null avant d'afficher le carousel
            widget.jsonData['composantes'] != null && widget.jsonData['composantes'].isNotEmpty ? Container(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              
              child: Column( // Contient le titre et le carousel
                crossAxisAlignment: CrossAxisAlignment.start, // Aligner les enfants à gauche
                children: [
                  Container( // Titre
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: const Text(
                      'Les composantes',
                      style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
                    ),
                  ),
              
                  const SizedBox(height: 10.0), // Sepateur entre le titre et le carousel
                  
                  SizedBox( // Conteneur du carousel
                    height: 200,
                    child: ListView.builder( // Création du carousel

                      scrollDirection: Axis.horizontal, // Defilement horizontal
                      itemCount: widget.jsonData['composantes'].length, // Nombre d'itemps du carousel
                      itemBuilder: (context, index) {
                         // Constructeur des items du carousel
                        return CarouselComposant( // Appel de la classe CarouselComposant
                          name: widget.jsonData['composantes'][index]['shortName'], // recupere le nom du composant directement du Json
                          image: 'assets/images/image_test.jpg', // remplacer par composantes[index]['pictures']
                          onTap: () {
                            // Modifier pour afficher la page de la composante
                            print('Vous avez appuyé sur ${widget.jsonData['composantes'][index]['shortName']}');
                          },
                        );

                      },

                    ),
                  ),

                ],
              ),
            ) : const Center( // Afficher un cercle de chargement si les données ne sont pas encore chargées
              child: CircularProgressIndicator()
            ),


            // Deuxieme enfant : la SearchBar
            Container(
              height: 50,
              width: double.maxFinite,
              padding: const EdgeInsets.all(8.0),
              margin:
                  const EdgeInsets.only(left: 10.0, right: 10.0, bottom: 20.0),
              child: SearchAnchor(
                builder: (BuildContext context, SearchController controller) {
                  return SearchBar(
                    hintText: "Rechercher...",
                    controller: controller,
                    padding: const MaterialStatePropertyAll<EdgeInsets>(
                        EdgeInsets.symmetric(horizontal: 16.0)),
                    onTap: () {
                      controller.openView();
                    },
                    onChanged: (_) {
                      controller.openView();
                    },
                    leading: const Icon(Icons.search),
                  );
                },
                suggestionsBuilder:
                    (BuildContext context, SearchController controller) {
                  return List<ListTile>.generate(5, (int index) {
                    final String item = 'item $index';
                    return ListTile(
                      title: Text(item),
                      onTap: () {
                        setState(() {
                          controller.closeView(item);
                        });
                      },
                    );
                  });
                },
              ),
            )
          ],
        )
      ),
    );
  }
}