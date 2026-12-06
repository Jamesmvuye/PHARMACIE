import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/main_shell.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/features/alerts/presentation/alerts_page.dart';
import 'package:pharmagest/features/alerts/presentation/requisition_page.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/chargement_page.dart';
import 'package:pharmagest/features/auth/presentation/connexion_page.dart';
import 'package:pharmagest/features/auth/presentation/premier_lancement_page.dart';
import 'package:pharmagest/features/dashboard/presentation/dashboard_page.dart';
import 'package:pharmagest/features/finance/presentation/finance_page.dart';
import 'package:pharmagest/features/inventory/presentation/inventory_page.dart';
import 'package:pharmagest/features/licence/presentation/licence_page.dart';
import 'package:pharmagest/features/patron/presentation/patron_page.dart';
import 'package:pharmagest/features/products/presentation/categories_page.dart';
import 'package:pharmagest/features/products/presentation/import_produits_page.dart';
import 'package:pharmagest/features/products/presentation/produit_form_page.dart';
import 'package:pharmagest/features/products/presentation/products_page.dart';
import 'package:pharmagest/features/purchases/presentation/lot_page.dart';
import 'package:pharmagest/features/purchases/presentation/nouvel_achat_page.dart';
import 'package:pharmagest/features/purchases/presentation/purchases_page.dart';
import 'package:pharmagest/features/sales/presentation/cloture_page.dart';
import 'package:pharmagest/features/sales/presentation/dette_client_page.dart';
import 'package:pharmagest/features/sales/presentation/dettes_page.dart';
import 'package:pharmagest/features/sales/presentation/sales_page.dart';
import 'package:pharmagest/features/sales/presentation/vente_detail_page.dart';
import 'package:pharmagest/features/sales/presentation/ventes_jour_page.dart';
import 'package:pharmagest/features/settings/presentation/employes_page.dart';
import 'package:pharmagest/features/settings/presentation/imprimante_page.dart';
import 'package:pharmagest/features/settings/presentation/journal_audit_page.dart';
import 'package:pharmagest/features/settings/presentation/pharmacie_page.dart';
import 'package:pharmagest/features/settings/presentation/sauvegarde_page.dart';
import 'package:pharmagest/features/settings/presentation/seuils_page.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/features/sync/presentation/compte_en_ligne_page.dart';
import 'package:pharmagest/features/sync/presentation/synchronisation_page.dart';

/// Page sans animation de transition : plus fluide sur les téléphones modestes.
Page<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

GoRoute _route(String path, Widget page, {List<RouteBase> routes = const []}) =>
    GoRoute(path: path, pageBuilder: (c, s) => _page(s, page), routes: routes);

final appRouterProvider = Provider<GoRouter>((ref) {
  // Réévalue les redirections à chaque changement de session.
  final rafraichir = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => rafraichir.value++);

  final router = GoRouter(
    initialLocation: Chemins.chargement,
    refreshListenable: rafraichir,
    redirect: (context, state) =>
        calculerRedirection(ref.read(authControllerProvider), state.uri.path),
    routes: [
      _route(Chemins.chargement, const ChargementPage()),
      _route(Chemins.premierLancement, const PremierLancementPage()),
      _route(Chemins.connexion, const ConnexionPage()),
      GoRoute(
        path: Chemins.compteEnLigne,
        pageBuilder: (c, s) => _page(
          s,
          CompteEnLignePage(
            key: ValueKey(s.uri.query),
            mode: s.uri.queryParameters['mode'] == ModeSync.patron.name
                ? ModeSync.patron
                : ModeSync.pharmacie,
          ),
        ),
      ),
      _route(Chemins.patron, const PatronPage()),
      ShellRoute(
        builder: (context, state, child) =>
            MainShell(location: state.uri.path, child: child),
        routes: [
          _route('/dashboard', const DashboardPage()),
          _route(
            '/sales',
            const SalesPage(),
            routes: [
              _route(
                'ventes',
                const VentesJourPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    pageBuilder: (c, s) => _page(
                      s,
                      VenteDetailPage(venteId: s.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
              _route('cloture', const CloturePage()),
              _route(
                'dettes',
                const DettesPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    pageBuilder: (c, s) => _page(
                      s,
                      DetteClientPage(clientId: s.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          _route(
            '/purchases',
            const PurchasesPage(),
            routes: [
              _route('nouveau', const NouvelAchatPage()),
              GoRoute(
                path: 'lots/:id',
                pageBuilder: (c, s) =>
                    _page(s, LotPage(lotId: s.pathParameters['id']!)),
              ),
            ],
          ),
          _route(
            '/products',
            const ProductsPage(),
            routes: [
              // Routes fixes AVANT ':id'.
              _route('nouveau', const ProduitFormPage()),
              _route('categories', const CategoriesPage()),
              _route('import', const ImportProduitsPage()),
              GoRoute(
                path: ':id',
                pageBuilder: (c, s) => _page(
                  s,
                  ProduitFormPage(produitId: s.pathParameters['id']),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/inventory',
            pageBuilder: (c, s) => _page(
              s,
              InventoryPage(
                key: ValueKey(s.uri.query),
                physique: s.uri.queryParameters['onglet'] == 'physique',
              ),
            ),
          ),
          _route('/finance', const FinancePage()),
          GoRoute(
            path: '/alerts',
            pageBuilder: (c, s) => _page(
              s,
              AlertsPage(
                // Clé : changer d'onglet par l'URL recrée la page.
                key: ValueKey(s.uri.query),
                onglet: s.uri.queryParameters['onglet'] == 'stock'
                    ? OngletAlertes.stock
                    : OngletAlertes.peremption,
              ),
            ),
            routes: [_route('requisition', const RequisitionPage())],
          ),
          _route(
            '/settings',
            const SettingsPage(),
            routes: [
              _route('employes', const EmployesPage()),
              _route('journal', const JournalAuditPage()),
              _route('imprimante', const ImprimantePage()),
              _route('synchronisation', const SynchronisationPage()),
              _route('licence', const LicencePage()),
              _route('pharmacie', const PharmaciePage()),
              _route('seuils', const SeuilsPage()),
              _route('sauvegarde', const SauvegardePage()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    rafraichir.dispose();
  });
  return router;
});
