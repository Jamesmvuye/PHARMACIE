import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Ouvre une copie de la base (fichier SQLite) : Android, Windows.
QueryExecutor ouvrirCopieBase(String chemin) => NativeDatabase(File(chemin));

/// La sauvegarde / restauration par fichier existe-t-elle sur cette plateforme ?
const sauvegardeFichierDisponible = true;
