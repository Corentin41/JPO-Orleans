/**
 * Classe contenant toutes les fonctions souvent utilisées
 */
class UtilsFunctions {

  // Enlève le début de la chaîne de l'image
  static String getCleanImage(String image) {
    return image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), '');
  }

  // TODO : formatage pour les textes (titres, sous-titres, descr, etc.)

}