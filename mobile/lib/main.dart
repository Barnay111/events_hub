import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/main_layout.dart';
import 'services/city_service.dart';
import 'services/clock_service.dart';
import 'services/favorites_service.dart';
import 'services/theme_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  await ThemeService.instance.load();
  ClockService.instance.start();
  await FavoritesService.instance.load();
  await CityService.instance.load();
  runApp(const EventHubApp());
}

/// Лицензии вшитых шрифтов попадают в стандартный экран лицензий Flutter.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final family in ['Inter', 'Outfit']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$family.txt');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

class EventHubApp extends StatefulWidget {
  const EventHubApp({super.key});

  @override
  State<EventHubApp> createState() => _EventHubAppState();
}

class _EventHubAppState extends State<EventHubApp> {
  @override
  void initState() {
    super.initState();
    ThemeService.instance.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    ThemeService.instance.removeListener(_onThemeChanged);
    super.dispose();
  }

  /// AppColors — геттеры, а не InheritedWidget, поэтому const-виджеты сами не узнают
  /// о смене темы: помечаем на перестройку всё дерево, не теряя состояние экранов.
  void _onThemeChanged() {
    setState(() {});
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final dark = ThemeService.instance.isDark;
    final iconBrightness = dark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light, // iOS
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: iconBrightness,
      ),
      child: MaterialApp(
        title: 'Tolqyn',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ru', 'RU'),
          Locale('kk', 'KZ'),
          Locale('en', 'US'),
        ],
        locale: const Locale('ru', 'RU'),
        home: const MainLayout(),
      ),
    );
  }
}
