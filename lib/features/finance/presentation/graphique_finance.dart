import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Couleurs des deux séries (palette catégorielle validée : bleu, orange ;
/// séparation daltonisme ΔE ≥ 26). L'orange a un contraste < 3:1 sur blanc :
/// le tableau par jour sous le graphique sert de vue texte.
const couleurVentes = Color(0xFF257DE0);
const couleurBenefice = Color(0xFFF47230);
const _grille = Color(0xFFE0E0E0);
const _texteAxe = Color(0xFF555555);

/// Ventes et bénéfice brut par jour sur le mois : barres groupées, un seul
/// axe (les deux séries sont en USD). Toucher un jour affiche ses valeurs.
class GraphiqueFinance extends StatefulWidget {
  const GraphiqueFinance({super.key, required this.jours});
  final List<JourFinancier> jours;

  @override
  State<GraphiqueFinance> createState() => _GraphiqueFinanceState();
}

class _GraphiqueFinanceState extends State<GraphiqueFinance> {
  int? _choisi;

  static const _marge = EdgeInsets.fromLTRB(64, 8, 8, 24);

  void _toucher(Offset p, Size taille) {
    final largeur = taille.width - _marge.horizontal;
    final n = widget.jours.length;
    if (n == 0 || largeur <= 0) return;
    final i = ((p.dx - _marge.left) / (largeur / n)).floor();
    setState(() => _choisi = i < 0 || i >= n ? null : i);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final j = _choisi == null ? null : widget.jours[_choisi!];
    Widget pastille(Color c, String texte) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(texte),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 4,
          children: [
            pastille(couleurVentes, t.financeColVentes),
            pastille(couleurBenefice, t.financeBeneficeBrut),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          j == null
              ? t.financeGraphiqueAide
              : t.financeGraphiqueJour(
                  '${j.jour.day}',
                  formaterMontant(j.ventes, Devise.usd),
                  formaterMontant(j.benefice, Devise.usd),
                ),
          key: const ValueKey('finance-graphique-detail'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 220,
          child: LayoutBuilder(
            builder: (context, c) => GestureDetector(
              key: const ValueKey('finance-graphique'),
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _toucher(d.localPosition, c.biggest),
              onHorizontalDragUpdate: (d) =>
                  _toucher(d.localPosition, c.biggest),
              child: Semantics(
                label: t.financeGraphiqueTitre,
                child: CustomPaint(
                  size: c.biggest,
                  painter: _Barres(
                    jours: widget.jours,
                    choisi: _choisi,
                    marge: _marge,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Barres extends CustomPainter {
  _Barres({required this.jours, required this.choisi, required this.marge});
  final List<JourFinancier> jours;
  final int? choisi;
  final EdgeInsets marge;

  /// Pas « rond » de l'axe (1, 2, 5 × 10^n) pour ~4 graduations.
  static double _pas(double etendue) {
    if (etendue <= 0) return 100;
    final brut = etendue / 4;
    final p = math.pow(10, (math.log(brut) / math.ln10).floor()).toDouble();
    for (final m in [1, 2, 5, 10]) {
      if (m * p >= brut) return m * p;
    }
    return 10 * p;
  }

  void _texte(Canvas c, String s, Offset o, {bool droite = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: const TextStyle(fontSize: 11, color: _texteAxe),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, droite ? o - Offset(tp.width, tp.height / 2) : o);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final zone = Rect.fromLTRB(
      marge.left,
      marge.top,
      size.width - marge.right,
      size.height - marge.bottom,
    );
    if (jours.isEmpty || zone.width <= 0) return;

    var max = 0;
    var min = 0;
    for (final j in jours) {
      max = math.max(max, math.max(j.ventes, j.benefice));
      min = math.min(min, j.benefice);
    }
    final pas = _pas((max - min).toDouble());
    final haut = max <= 0 ? pas : (max / pas).ceil() * pas;
    final bas = min >= 0 ? 0.0 : (min / pas).floor() * pas;
    double y(num v) => zone.bottom - (v - bas) / (haut - bas) * zone.height;

    // Grille et axe (discrets).
    final grille = Paint()
      ..color = _grille
      ..strokeWidth = 1;
    for (var v = bas; v <= haut + 0.001; v += pas) {
      canvas.drawLine(
        Offset(zone.left, y(v)),
        Offset(zone.right, y(v)),
        grille,
      );
      _texte(
        canvas,
        formaterMontant(v.round(), Devise.usd),
        Offset(zone.left - 6, y(v)),
        droite: true,
      );
    }
    canvas.drawLine(
      Offset(zone.left, y(0)),
      Offset(zone.right, y(0)),
      Paint()
        ..color = _texteAxe
        ..strokeWidth = 1,
    );

    final colonne = zone.width / jours.length;
    if (choisi != null) {
      canvas.drawRect(
        Rect.fromLTWH(
          zone.left + choisi! * colonne,
          zone.top,
          colonne,
          zone.height,
        ),
        Paint()..color = const Color(0x14000000),
      );
    }
    final barre = math.max(1.0, math.min(12.0, (colonne - 6) / 2));
    for (var i = 0; i < jours.length; i++) {
      final j = jours[i];
      final centre = zone.left + (i + 0.5) * colonne;
      for (final (k, v, couleur) in [
        (0, j.ventes, couleurVentes),
        (1, j.benefice, couleurBenefice),
      ]) {
        if (v == 0) continue;
        // 2 px d'écart entre les deux barres d'un même jour.
        final gauche = k == 0 ? centre - 1 - barre : centre + 1;
        final r = Rect.fromLTRB(
          gauche,
          math.min(y(v), y(0)),
          gauche + barre,
          math.max(y(v), y(0)),
        );
        final rayon = Radius.circular(math.min(4, barre / 2));
        canvas.drawRRect(
          v > 0
              ? RRect.fromRectAndCorners(r, topLeft: rayon, topRight: rayon)
              : RRect.fromRectAndCorners(
                  r,
                  bottomLeft: rayon,
                  bottomRight: rayon,
                ),
          Paint()..color = couleur,
        );
      }
      final jour = j.jour.day;
      if (jour == 1 || jour % 5 == 0) {
        _texte(canvas, '$jour', Offset(centre - 6, zone.bottom + 4));
      }
    }
  }

  @override
  bool shouldRepaint(_Barres old) => old.jours != jours || old.choisi != choisi;
}
