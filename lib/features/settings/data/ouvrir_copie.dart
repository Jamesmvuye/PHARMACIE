import 'package:drift/drift.dart';

/// Version web : pas de fichier local, la restauration manuelle n'est pas
/// disponible (voir `ouvrir_copie_native.dart`).
QueryExecutor ouvrirCopieBase(String chemin) =>
    throw UnsupportedError('Restauration manuelle indisponible sur le web.');

/// La sauvegarde / restauration par fichier existe-t-elle sur cette plateforme ?
const sauvegardeFichierDisponible = false;
