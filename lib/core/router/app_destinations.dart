import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/enums.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Une entrée du menu principal, avec la permission qui la rend visible.
class AppDestination {
  const AppDestination({
    required this.path,
    required this.icon,
    required this.label,
    required this.permission,
  });

  final String path;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final Permission permission;
}

/// Entrées du menu principal, dans l'ordre d'affichage.
final List<AppDestination> appDestinations = [
  AppDestination(
    path: '/dashboard',
    icon: Icons.dashboard_outlined,
    label: (l) => l.menuDashboard,
    permission: Permission.tableauDeBord,
  ),
  AppDestination(
    path: '/sales',
    icon: Icons.point_of_sale,
    label: (l) => l.menuSales,
    permission: Permission.ventes,
  ),
  AppDestination(
    path: '/purchases',
    icon: Icons.local_shipping_outlined,
    label: (l) => l.menuPurchases,
    permission: Permission.achats,
  ),
  AppDestination(
    path: '/products',
    icon: Icons.medication_outlined,
    label: (l) => l.menuProducts,
    permission: Permission.produits,
  ),
  AppDestination(
    path: '/inventory',
    icon: Icons.inventory_2_outlined,
    label: (l) => l.menuInventory,
    permission: Permission.inventaire,
  ),
  AppDestination(
    path: '/finance',
    icon: Icons.account_balance_wallet_outlined,
    label: (l) => l.menuFinance,
    permission: Permission.finances,
  ),
  AppDestination(
    path: '/alerts',
    icon: Icons.notifications_active_outlined,
    label: (l) => l.menuAlerts,
    permission: Permission.alertes,
  ),
  AppDestination(
    path: '/settings',
    icon: Icons.settings_outlined,
    label: (l) => l.menuSettings,
    permission: Permission.parametres,
  ),
];

/// Entrées visibles pour un rôle (les menus interdits sont masqués).
List<AppDestination> destinationsPour(RoleUtilisateur role) =>
    appDestinations.where((d) => aLaPermission(role, d.permission)).toList();
