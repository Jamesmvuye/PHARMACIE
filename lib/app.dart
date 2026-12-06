import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/app_router.dart';
import 'package:pharmagest/core/theme/app_theme.dart';
import 'package:pharmagest/features/settings/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

class PharmaGestApp extends ConsumerWidget {
  const PharmaGestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: ref.watch(appRouterProvider),
      locale: ref.watch(langueProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: delegatesPharmaGest,
    );
  }
}

/// Flutter ne fournit pas les textes système (boutons OK, calendrier…) en
/// lingala : ils sont pris en français. Le swahili est fourni par Flutter.
final delegatesPharmaGest = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  const _RepliFrancais<MaterialLocalizations>(
    GlobalMaterialLocalizations.delegate,
  ),
  const _RepliFrancais<WidgetsLocalizations>(
    GlobalWidgetsLocalizations.delegate,
  ),
  const _RepliFrancais<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  ...GlobalMaterialLocalizations.delegates,
];

class _RepliFrancais<T> extends LocalizationsDelegate<T> {
  const _RepliFrancais(this._base);
  final LocalizationsDelegate<T> _base;

  static const _langues = {'ln'};

  @override
  bool isSupported(Locale locale) => _langues.contains(locale.languageCode);

  @override
  Future<T> load(Locale locale) => _base.load(const Locale('fr'));

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;
}
