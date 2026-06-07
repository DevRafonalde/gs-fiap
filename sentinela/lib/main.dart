import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/datasources/api_client.dart';
import 'data/datasources/firms_remote_datasource.dart';
import 'data/datasources/sentinela_api.dart';
import 'data/repositories/fire_repository_api_impl.dart';
import 'data/repositories/fire_repository_impl.dart';
import 'domain/repositories/fire_repository.dart';
import 'l10n/app_localizations.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/fire_provider.dart';
import 'presentation/providers/incident_provider.dart';
import 'presentation/providers/location_provider.dart';
import 'presentation/providers/report_provider.dart';
import 'presentation/providers/settings_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition Root - instancia as dependencias uma unica vez.
  final apiClient = ApiClient(AppConfig.apiBaseUrl);
  final api = SentinelaApi(apiClient);

  // Focos vem do backend (/api/fires, que faz proxy da FIRMS). Em caso de
  // backend indisponivel, cai no acesso direto / modo demonstracao.
  final FireRepository fireFallback = FireRepositoryImpl(
    remote: FirmsRemoteDataSource(),
  );
  final FireRepository fireRepository = FireRepositoryApiImpl(
    api: api,
    fallback: fireFallback,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<SentinelaApi>.value(value: api),
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
        ChangeNotifierProvider(create: (_) => SettingsController()..load()),
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(api: api, client: apiClient)..restore(),
        ),
        ChangeNotifierProvider(
          create: (_) => FireProvider(repository: fireRepository)..load(),
        ),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider(api: api)),
        ChangeNotifierProvider(create: (_) => IncidentProvider(api: api)),
      ],
      child: const SentinelaApp(),
    ),
  );
}
