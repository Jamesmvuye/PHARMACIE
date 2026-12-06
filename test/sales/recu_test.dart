import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/sales/data/impression.dart';
import 'package:pharmagest/features/sales/domain/escpos.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';

import '../database/outils_test_db.dart';

const _libelles = LibellesRecu(
  vente: 'Vente',
  date: 'Date',
  vendeur: 'Vendeur',
  client: 'Client',
  total: 'TOTAL',
  soit: 'Soit',
  taux: 'Taux',
  paiement: 'Paiement',
  reference: 'Réf.',
  patient: 'Patient',
  prescripteur: 'Prescripteur',
  annulee: 'ANNULÉE',
  merci: 'Merci de votre visite',
);

Recu _recu({bool annulee = false}) => Recu(
  pharmacie: 'Pharmacie de la Paix',
  adresse: 'Av. Lumumba 12, Lubumbashi',
  telephone: '+243 990 000 000',
  numero: 'V20261204-0007',
  date: DateTime(2026, 12, 4, 9, 5),
  vendeur: 'Cathy',
  articles: const [
    ArticleRecu(
      designation: 'Paracétamol 500 mg comprimés sécables',
      quantite: 2,
      unite: 'bte',
      prixUnitaire: 300,
      total: 600,
    ),
    ArticleRecu(
      designation: 'Sirop toux',
      quantite: 1,
      unite: 'flacon',
      prixUnitaire: 450,
      total: 450,
    ),
  ],
  total: 1050,
  devise: Devise.usd,
  taux: 2800,
  modePaiement: 'M-Pesa',
  reference: 'MP-77',
  annulee: annulee,
);

void main() {
  group('Mise en page', () {
    for (final largeur in LargeurTicket.values) {
      test(
        '${largeur.name} : aucune ligne ne dépasse ${largeur.colonnes} car.',
        () {
          final texte = enTexte(
            mettreEnPage(_recu(), _libelles, largeur: largeur),
            largeur,
          );
          for (final ligne in texte.split('\n')) {
            expect(
              ligne.length,
              lessThanOrEqualTo(largeur.colonnes),
              reason: ligne,
            );
          }
        },
      );
    }

    test('nom, articles, total dans les deux monnaies, paiement, vendeur', () {
      final texte = enTexte(
        mettreEnPage(_recu(), _libelles),
        LargeurTicket.mm58,
      );
      expect(texte, contains('Pharmacie'));
      expect(texte, contains('Sirop toux'));
      expect(texte, contains('2 bte x 3,00 \$'));
      expect(texte, matches(RegExp(r'TOTAL +10,50 \$')));
      expect(texte, matches(RegExp(r'Soit +29 400 FC'))); // 10,50 × 2 800
      expect(texte, contains('1 \$ = 2 800 FC'));
      expect(texte, matches(RegExp(r'Paiement +M-Pesa')));
      expect(texte, matches(RegExp(r'Vendeur +Cathy')));
      expect(texte, contains('MP-77'));
      expect(texte, isNot(contains('ANNULÉE')));
      expect(
        enTexte(
          mettreEnPage(_recu(annulee: true), _libelles),
          LargeurTicket.mm58,
        ),
        contains('ANNULÉE'),
      );
    });
  });

  group('ESC/POS', () {
    test('initialisation, texte, coupe', () {
      final octets = genererEscPos(
        mettreEnPage(_recu(), _libelles),
        largeur: LargeurTicket.mm58,
      );
      expect(octets.take(2), EscPos.init);
      expect(octets.sublist(octets.length - 4), EscPos.couper);
      expect(octets.every((o) => o >= 0 && o <= 255), isTrue);
      // Sans page de code : aucun octet ≥ 0x80, « é » devient « e ».
      expect(octets.where((o) => o >= 0x80), isEmpty);
      expect(String.fromCharCodes(octets), contains('Paracetamol'));
    });

    test('avec accents : page PC850', () {
      final octets = genererEscPos(
        mettreEnPage(_recu(), _libelles),
        largeur: LargeurTicket.mm80,
        accents: true,
      );
      expect(octets.sublist(2, 5), EscPos.pageCode850);
      expect(octets, contains(0x82)); // é
      expect(encoderTexte('Réf. ÉTÉ', accents: false), 'Ref. ETE'.codeUnits);
      expect(encoderTexte('2 800', accents: false), '2 800'.codeUnits);
    });
  });

  group('Imprimante', () {
    late AppDatabase db;
    setUp(() => db = ouvrirBaseDeTest());
    tearDown(() => db.close());

    test('réglages enregistrés sur l\'appareil', () async {
      final service = ImpressionService(db);
      expect((await service.config()).configuree, isFalse);
      await service.enregistrer(
        const ConfigImprimante(
          type: TypeImprimante.bluetooth,
          adresse: '66:02:BD:06:18:7B',
          nom: 'MTP-II',
          largeur: LargeurTicket.mm80,
          accents: true,
          impressionAuto: false,
        ),
      );
      final c = await service.config();
      expect(c.type, TypeImprimante.bluetooth);
      expect(c.adresse, '66:02:BD:06:18:7B');
      expect(c.largeur, LargeurTicket.mm80);
      expect(c.accents, isTrue);
      expect(c.impressionAuto, isFalse);
    });

    test('envoie les octets ESC/POS au transport choisi', () async {
      final faux = _FauxTransport();
      final service = ImpressionService(db, fabrique: (_) => faux);
      await expectLater(
        service.imprimer(mettreEnPage(_recu(), _libelles)),
        throwsA(isA<ImpressionException>()), // pas encore configurée
      );
      await service.enregistrer(
        const ConfigImprimante(type: TypeImprimante.windows, adresse: 'POS-58'),
      );
      await service.imprimer(mettreEnPage(_recu(), _libelles));
      expect(faux.adresse, 'POS-58');
      expect(faux.octets!.take(2), EscPos.init);
    });
  });
}

class _FauxTransport implements TransportImprimante {
  String? adresse;
  List<int>? octets;

  @override
  Future<List<ImprimanteTrouvee>> lister() async => const [];

  @override
  Future<void> envoyer(String adresse, List<int> octets) async {
    this.adresse = adresse;
    this.octets = octets;
  }
}
