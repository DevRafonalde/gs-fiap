import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Internacionalizacao leve do Sentinela (PT, EN, ES, FR), sem codegen.
/// Use: S.of(context).t('chave'). O idioma e controlado por [LocaleController].

const List<Locale> kSupportedLocales = [
  Locale('pt'),
  Locale('en'),
  Locale('es'),
  Locale('fr'),
];

const Map<String, String> kLanguageNames = {
  'pt': 'Português',
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
};

class LocaleController extends ChangeNotifier {
  static const _key = 'sentinela_locale';
  Locale _locale = const Locale('pt');
  Locale get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null && kSupportedLocales.any((l) => l.languageCode == code)) {
      _locale = Locale(code);
      notifyListeners();
    }
  }

  Future<void> setLocale(String code) async {
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }
}

class S {
  final String code;
  const S(this.code);

  static S of(BuildContext context) =>
      S(context.watch<LocaleController>().locale.languageCode);

  String t(String key) {
    final entry = _t[key];
    if (entry == null) return key;
    return entry[code] ?? entry['pt'] ?? key;
  }
}

const Map<String, Map<String, String>> _t = {
  'app_tagline': {
    'pt': 'Olhos de satélite contra o fogo',
    'en': 'Satellite eyes against wildfire',
    'es': 'Ojos de satélite contra el fuego',
    'fr': 'Des yeux satellites contre le feu',
  },
  // ---- Navegacao ----
  'nav_home': {'pt': 'Início', 'en': 'Home', 'es': 'Inicio', 'fr': 'Accueil'},
  'nav_map': {'pt': 'Mapa', 'en': 'Map', 'es': 'Mapa', 'fr': 'Carte'},
  'nav_alerts': {'pt': 'Alertas', 'en': 'Alerts', 'es': 'Alertas', 'fr': 'Alertes'},
  'nav_report': {'pt': 'Reportar', 'en': 'Report', 'es': 'Reportar', 'fr': 'Signaler'},
  'nav_incidents': {'pt': 'Ocorrências', 'en': 'Incidents', 'es': 'Incidencias', 'fr': 'Incidents'},
  'nav_account': {'pt': 'Conta', 'en': 'Account', 'es': 'Cuenta', 'fr': 'Compte'},
  'nav_panel': {'pt': 'Painel', 'en': 'Panel', 'es': 'Panel', 'fr': 'Tableau'},
  // ---- Painel (dashboard) ----
  'panel_title': {'pt': 'Painel de monitoramento', 'en': 'Monitoring panel', 'es': 'Panel de monitoreo', 'fr': 'Tableau de suivi'},
  'panel_active': {'pt': 'Focos ativos', 'en': 'Active fires', 'es': 'Focos activos', 'fr': 'Foyers actifs'},
  'panel_critical': {'pt': 'Focos críticos', 'en': 'Critical fires', 'es': 'Focos críticos', 'fr': 'Foyers critiques'},
  'panel_immediate': {'pt': 'Atenção imediata', 'en': 'Immediate attention', 'es': 'Atención inmediata', 'fr': 'Attention immédiate'},
  'panel_frp': {'pt': 'Energia total (FRP)', 'en': 'Total energy (FRP)', 'es': 'Energía total (FRP)', 'fr': 'Énergie totale (FRP)'},
  'panel_within': {'pt': 'Em raio de 100 km', 'en': 'Within 100 km', 'es': 'En radio de 100 km', 'fr': 'Dans un rayon de 100 km'},
  'panel_no_location': {'pt': 'Sem localização', 'en': 'No location', 'es': 'Sin ubicación', 'fr': 'Sans localisation'},
  'panel_from_pos': {'pt': 'da sua posição', 'en': 'from your position', 'es': 'de tu posición', 'fr': 'de votre position'},
  'panel_severity_dist': {'pt': 'Distribuição por severidade', 'en': 'Distribution by severity', 'es': 'Distribución por severidad', 'fr': 'Répartition par gravité'},
  'panel_proportion': {'pt': 'Proporção dos focos', 'en': 'Fire proportion', 'es': 'Proporción de focos', 'fr': 'Proportion des foyers'},
  'panel_history': {'pt': 'Histórico de focos (replay)', 'en': 'Fire history (replay)', 'es': 'Histórico de focos (replay)', 'fr': 'Historique des foyers (relecture)'},
  'panel_no_data': {'pt': 'Sem dados', 'en': 'No data', 'es': 'Sin datos', 'fr': 'Aucune donnée'},
  'panel_history_unavailable': {'pt': 'Histórico indisponível (backend offline ou modo demo de 1 dia).', 'en': 'History unavailable (backend offline or 1-day demo mode).', 'es': 'Histórico no disponible (backend offline o modo demo de 1 día).', 'fr': 'Historique indisponible (backend hors ligne ou mode démo 1 jour).'},
  'panel_revealing': {'pt': 'Revelando', 'en': 'Revealing', 'es': 'Revelando', 'fr': 'Affichage'},
  'panel_of': {'pt': 'de', 'en': 'of', 'es': 'de', 'fr': 'de'},
  'panel_days': {'pt': 'dia(s)', 'en': 'day(s)', 'es': 'día(s)', 'fr': 'jour(s)'},
  // ---- Home ----
  'home_greeting': {'pt': 'Olá', 'en': 'Hello', 'es': 'Hola', 'fr': 'Bonjour'},
  'home_risk_label': {'pt': 'Risco de fogo hoje', 'en': 'Fire risk today', 'es': 'Riesgo de incendio hoy', 'fr': "Risque d'incendie aujourd'hui"},
  'risk_low': {'pt': 'Baixo', 'en': 'Low', 'es': 'Bajo', 'fr': 'Faible'},
  'risk_medium': {'pt': 'Médio', 'en': 'Medium', 'es': 'Medio', 'fr': 'Moyen'},
  'risk_high': {'pt': 'Alto', 'en': 'High', 'es': 'Alto', 'fr': 'Élevé'},
  'risk_very_high': {'pt': 'Muito alto', 'en': 'Very high', 'es': 'Muy alto', 'fr': 'Très élevé'},
  'risk': {'pt': 'RISCO', 'en': 'RISK', 'es': 'RIESGO', 'fr': 'RISQUE'},
  'home_risk_desc': {
    'pt': 'Tempo seco e vento forte. Evite uso de fogo; a fumaça pode afetar a saúde.',
    'en': 'Dry weather and strong wind. Avoid any fire; smoke may affect health.',
    'es': 'Tiempo seco y viento fuerte. Evite el fuego; el humo puede afectar la salud.',
    'fr': "Temps sec et vent fort. Évitez tout feu ; la fumée peut nuire à la santé.",
  },
  'kpi_hot24': {'pt': 'Focos 24h', 'en': 'Hotspots 24h', 'es': 'Focos 24h', 'fr': 'Foyers 24h'},
  'kpi_critical': {'pt': 'Críticos', 'en': 'Critical', 'es': 'Críticos', 'fr': 'Critiques'},
  'kpi_air': {'pt': 'Ar (AQI)', 'en': 'Air (AQI)', 'es': 'Aire (AQI)', 'fr': 'Air (AQI)'},
  'kpi_within100': {'pt': 'Em 100 km', 'en': 'Within 100 km', 'es': 'En 100 km', 'fr': 'Sous 100 km'},
  'home_near': {'pt': 'focos a menos de {d} km', 'en': 'hotspots within {d} km', 'es': 'focos a menos de {d} km', 'fr': 'foyers à moins de {d} km'},
  'home_near_sub': {'pt': 'Toque para ver no mapa', 'en': 'Tap to view on map', 'es': 'Toca para ver en el mapa', 'fr': 'Touchez pour voir sur la carte'},
  'home_trend': {'pt': 'Focos · últimos 7 dias', 'en': 'Hotspots · last 7 days', 'es': 'Focos · últimos 7 días', 'fr': 'Foyers · 7 derniers jours'},
  'home_quick': {'pt': 'Ações rápidas', 'en': 'Quick actions', 'es': 'Acciones rápidas', 'fr': 'Actions rapides'},
  'home_my_areas': {'pt': 'Minhas áreas', 'en': 'My areas', 'es': 'Mis áreas', 'fr': 'Mes zones'},
  'home_events': {'pt': 'Eventos recentes', 'en': 'Recent events', 'es': 'Eventos recientes', 'fr': 'Événements récents'},
  // ---- Mapa ----
  'map_title': {'pt': 'Mapa de focos', 'en': 'Hotspot map', 'es': 'Mapa de focos', 'fr': 'Carte des foyers'},
  'map_search': {'pt': 'Buscar local (cidade, bioma)…', 'en': 'Search place (city, biome)…', 'es': 'Buscar lugar (ciudad, bioma)…', 'fr': 'Rechercher un lieu…'},
  'map_count': {'pt': 'focos', 'en': 'hotspots', 'es': 'focos', 'fr': 'foyers'},
  'layer_hotspots': {'pt': 'Focos', 'en': 'Hotspots', 'es': 'Focos', 'fr': 'Foyers'},
  'layer_spread': {'pt': 'Propagação', 'en': 'Spread', 'es': 'Propagación', 'fr': 'Propagation'},
  'layer_risk': {'pt': 'Risco', 'en': 'Risk', 'es': 'Riesgo', 'fr': 'Risque'},
  'layer_satellite': {'pt': 'Satélite', 'en': 'Satellite', 'es': 'Satélite', 'fr': 'Satellite'},
  'legend_intensity': {'pt': 'Intensidade (FRP)', 'en': 'Intensity (FRP)', 'es': 'Intensidad (FRP)', 'fr': 'Intensité (FRP)'},
  'sev_low': {'pt': 'Baixa', 'en': 'Low', 'es': 'Baja', 'fr': 'Faible'},
  'sev_moderate': {'pt': 'Moderada', 'en': 'Moderate', 'es': 'Moderada', 'fr': 'Modérée'},
  'sev_high': {'pt': 'Alta', 'en': 'High', 'es': 'Alta', 'fr': 'Élevée'},
  'sev_critical': {'pt': 'Crítica', 'en': 'Critical', 'es': 'Crítica', 'fr': 'Critique'},
  'satellite_layers': {'pt': 'Camadas de satélite', 'en': 'Satellite layers', 'es': 'Capas de satélite', 'fr': 'Couches satellite'},
  'layer_base_only': {'pt': 'Apenas mapa base', 'en': 'Base map only', 'es': 'Solo mapa base', 'fr': 'Carte de base seule'},
  // ---- Alertas ----
  'alerts_title': {'pt': 'Alertas', 'en': 'Alerts', 'es': 'Alertas', 'fr': 'Alertes'},
  'alerts_tab_active': {'pt': 'Focos ativos', 'en': 'Active hotspots', 'es': 'Focos activos', 'fr': 'Foyers actifs'},
  'alerts_tab_evac': {'pt': 'Evacuação', 'en': 'Evacuation', 'es': 'Evacuación', 'fr': 'Évacuation'},
  'alerts_empty': {'pt': 'Nenhum foco no filtro atual.', 'en': 'No hotspots in current filter.', 'es': 'Sin focos en el filtro actual.', 'fr': 'Aucun foyer dans le filtre actuel.'},
  'km_from_you': {'pt': 'km de você', 'en': 'km from you', 'es': 'km de ti', 'fr': 'km de vous'},
  'shelters_nearby': {'pt': 'Pontos de apoio próximos', 'en': 'Nearby support points', 'es': 'Puntos de apoyo cercanos', 'fr': "Points d'appui proches"},
  'global_events': {'pt': 'Eventos globais (NASA EONET)', 'en': 'Global events (NASA EONET)', 'es': 'Eventos globales (NASA EONET)', 'fr': 'Événements mondiaux (NASA EONET)'},
  // ---- Reportar ----
  'report_title': {'pt': 'Reportar foco', 'en': 'Report a hotspot', 'es': 'Reportar foco', 'fr': 'Signaler un foyer'},
  'report_photo': {'pt': 'Toque para fotografar fogo ou fumaça', 'en': 'Tap to photograph fire or smoke', 'es': 'Toca para fotografiar fuego o humo', 'fr': 'Touchez pour photographier feu ou fumée'},
  'report_type': {'pt': 'Tipo de ocorrência', 'en': 'Occurrence type', 'es': 'Tipo de incidencia', 'fr': "Type d'incident"},
  'type_fire': {'pt': 'Fogo ativo', 'en': 'Active fire', 'es': 'Fuego activo', 'fr': 'Feu actif'},
  'type_smoke': {'pt': 'Fumaça', 'en': 'Smoke', 'es': 'Humo', 'fr': 'Fumée'},
  'type_dense_smoke': {'pt': 'Fumaça densa', 'en': 'Dense smoke', 'es': 'Humo denso', 'fr': 'Fumée dense'},
  'location': {'pt': 'Localização', 'en': 'Location', 'es': 'Ubicación', 'fr': 'Localisation'},
  'gps_active': {'pt': 'GPS ativo', 'en': 'GPS active', 'es': 'GPS activo', 'fr': 'GPS actif'},
  'description_optional': {'pt': 'Descrição (opcional)', 'en': 'Description (optional)', 'es': 'Descripción (opcional)', 'fr': 'Description (facultatif)'},
  'report_hint': {'pt': 'Ex.: fogo próximo à rodovia, vento forte…', 'en': 'E.g.: fire near the highway, strong wind…', 'es': 'Ej.: fuego cerca de la carretera, viento fuerte…', 'fr': 'Ex. : feu près de la route, vent fort…'},
  'send_report': {'pt': 'Enviar reporte', 'en': 'Send report', 'es': 'Enviar reporte', 'fr': 'Envoyer le signalement'},
  'report_sent': {'pt': 'Reporte enviado. Obrigado por colaborar!', 'en': 'Report sent. Thanks for contributing!', 'es': '¡Reporte enviado. Gracias por colaborar!', 'fr': 'Signalement envoyé. Merci !'},
  // ---- Ocorrencias ----
  'incidents_title': {'pt': 'Ocorrências', 'en': 'Incidents', 'es': 'Incidencias', 'fr': 'Incidents'},
  'tab_dispatch': {'pt': 'Despacho', 'en': 'Dispatch', 'es': 'Despacho', 'fr': 'Répartition'},
  'tab_moderation': {'pt': 'Moderação', 'en': 'Moderation', 'es': 'Moderación', 'fr': 'Modération'},
  'dispatch_team': {'pt': 'Enviar equipe', 'en': 'Send team', 'es': 'Enviar equipo', 'fr': "Envoyer l'équipe"},
  'mark_controlled': {'pt': 'Marcar controlada', 'en': 'Mark contained', 'es': 'Marcar controlada', 'fr': 'Marquer maîtrisé'},
  'validate': {'pt': 'Validar', 'en': 'Validate', 'es': 'Validar', 'fr': 'Valider'},
  'reject': {'pt': 'Recusar', 'en': 'Reject', 'es': 'Rechazar', 'fr': 'Rejeter'},
  'status_analysis': {'pt': 'Em análise', 'en': 'Under review', 'es': 'En análisis', 'fr': 'En analyse'},
  'status_field': {'pt': 'Em campo', 'en': 'In field', 'es': 'En campo', 'fr': 'Sur le terrain'},
  'status_controlled': {'pt': 'Controlada', 'en': 'Contained', 'es': 'Controlada', 'fr': 'Maîtrisé'},
  'no_pending_reports': {'pt': 'Nenhum reporte pendente.', 'en': 'No pending reports.', 'es': 'Sin reportes pendientes.', 'fr': 'Aucun signalement en attente.'},
  'no_incidents': {'pt': 'Nenhuma ocorrência aberta.', 'en': 'No open incidents.', 'es': 'Sin incidencias abiertas.', 'fr': 'Aucun incident en cours.'},
  // ---- Conta ----
  'account_title': {'pt': 'Conta', 'en': 'Account', 'es': 'Cuenta', 'fr': 'Compte'},
  'agent_profile': {'pt': 'Perfil do agente', 'en': 'Agent profile', 'es': 'Perfil del agente', 'fr': "Profil de l'agent"},
  'citizen_contributor': {'pt': 'Cidadão contribuidor', 'en': 'Citizen contributor', 'es': 'Ciudadano colaborador', 'fr': 'Citoyen contributeur'},
  'civil_defense_agent': {'pt': 'Agente da Defesa Civil', 'en': 'Civil Defense agent', 'es': 'Agente de Protección Civil', 'fr': 'Agent de la Protection civile'},
  'points': {'pt': 'pontos', 'en': 'points', 'es': 'puntos', 'fr': 'points'},
  'appearance': {'pt': 'Aparência', 'en': 'Appearance', 'es': 'Apariencia', 'fr': 'Apparence'},
  'theme_light': {'pt': 'Claro', 'en': 'Light', 'es': 'Claro', 'fr': 'Clair'},
  'theme_dark': {'pt': 'Escuro', 'en': 'Dark', 'es': 'Oscuro', 'fr': 'Sombre'},
  'theme_system': {'pt': 'Sistema', 'en': 'System', 'es': 'Sistema', 'fr': 'Système'},
  'language': {'pt': 'Idioma', 'en': 'Language', 'es': 'Idioma', 'fr': 'Langue'},
  'accessibility': {'pt': 'Acessibilidade', 'en': 'Accessibility', 'es': 'Accesibilidad', 'fr': 'Accessibilité'},
  'text_size': {'pt': 'Tamanho do texto', 'en': 'Text size', 'es': 'Tamaño del texto', 'fr': 'Taille du texte'},
  'colorblind_mode': {'pt': 'Modo daltônico', 'en': 'Color-blind mode', 'es': 'Modo daltónico', 'fr': 'Mode daltonien'},
  'data_sources': {'pt': 'Fontes de dados', 'en': 'Data sources', 'es': 'Fuentes de datos', 'fr': 'Sources de données'},
  'logout': {'pt': 'Sair', 'en': 'Log out', 'es': 'Salir', 'fr': 'Déconnexion'},
  'my_reports': {'pt': 'Meus reportes', 'en': 'My reports', 'es': 'Mis reportes', 'fr': 'Mes signalements'},
  'login_cta': {'pt': 'Entrar ou criar conta', 'en': 'Sign in or create account', 'es': 'Entrar o crear cuenta', 'fr': 'Se connecter ou créer un compte'},
  // ---- Detalhe ----
  'detail_frp': {'pt': 'Potência (FRP)', 'en': 'Power (FRP)', 'es': 'Potencia (FRP)', 'fr': 'Puissance (FRP)'},
  'detail_confidence': {'pt': 'Confiança', 'en': 'Confidence', 'es': 'Confianza', 'fr': 'Confiance'},
  'detail_spread': {'pt': 'Propagação (vento)', 'en': 'Spread (wind)', 'es': 'Propagación (viento)', 'fr': 'Propagation (vent)'},
  'detail_air': {'pt': 'Qualidade do ar', 'en': 'Air quality', 'es': 'Calidad del aire', 'fr': "Qualité de l'air"},
  'detail_communities': {'pt': 'Comunidades em 10 km', 'en': 'Communities within 10 km', 'es': 'Comunidades en 10 km', 'fr': 'Communautés à 10 km'},
  'detail_coords': {'pt': 'Coordenadas', 'en': 'Coordinates', 'es': 'Coordenadas', 'fr': 'Coordonnées'},
  'detail_severity': {'pt': 'Severidade', 'en': 'Severity', 'es': 'Severidad', 'fr': 'Gravité'},
  'open_route': {'pt': 'Abrir rota', 'en': 'Open route', 'es': 'Abrir ruta', 'fr': "Ouvrir l'itinéraire"},
  'share': {'pt': 'Compartilhar', 'en': 'Share', 'es': 'Compartir', 'fr': 'Partager'},
  'report_to_civil_defense': {'pt': 'Reportar à defesa civil', 'en': 'Report to civil defense', 'es': 'Reportar a protección civil', 'fr': 'Signaler à la protection civile'},
  // ---- Comuns ----
  'updated_now': {'pt': 'atualizado agora', 'en': 'updated just now', 'es': 'actualizado ahora', 'fr': "mis à jour à l'instant"},
  'updated_min_ago': {'pt': 'atualizado há {m} min', 'en': 'updated {m} min ago', 'es': 'actualizado hace {m} min', 'fr': 'mis à jour il y a {m} min'},
  'retry': {'pt': 'Tentar de novo', 'en': 'Try again', 'es': 'Reintentar', 'fr': 'Réessayer'},
  'undo': {'pt': 'Desfazer', 'en': 'Undo', 'es': 'Deshacer', 'fr': 'Annuler'},
  'offline_banner': {'pt': 'Sem conexão · mostrando dados em cache', 'en': 'Offline · showing cached data', 'es': 'Sin conexión · datos en caché', 'fr': 'Hors ligne · données en cache'},
  'demo_mode': {'pt': 'Modo demonstração · dados simulados', 'en': 'Demo mode · simulated data', 'es': 'Modo demostración · datos simulados', 'fr': 'Mode démo · données simulées'},
  'backend_offline': {'pt': 'Servidor indisponível.', 'en': 'Server unavailable.', 'es': 'Servidor no disponible.', 'fr': 'Serveur indisponible.'},
  'saved': {'pt': 'Salvo', 'en': 'Saved', 'es': 'Guardado', 'fr': 'Enregistré'},
  'removed': {'pt': 'Removido', 'en': 'Removed', 'es': 'Eliminado', 'fr': 'Supprimé'},
  // ---- Notificacoes ----
  'notifications': {'pt': 'Notificações', 'en': 'Notifications', 'es': 'Notificaciones', 'fr': 'Notifications'},
  // ---- Onboarding ----
  'ob1_title': {'pt': 'Satélites vigiando 24/7', 'en': 'Satellites watching 24/7', 'es': 'Satélites vigilando 24/7', 'fr': 'Satellites en veille 24/7'},
  'ob1_text': {'pt': 'Focos de calor da NASA FIRMS sobre o seu território, atualizados continuamente.', 'en': 'NASA FIRMS hotspots over your territory, continuously updated.', 'es': 'Focos de la NASA FIRMS sobre tu territorio, actualizados continuamente.', 'fr': 'Foyers NASA FIRMS sur votre territoire, mis à jour en continu.'},
  'ob2_title': {'pt': 'Alertas no seu raio', 'en': 'Alerts in your radius', 'es': 'Alertas en tu radio', 'fr': 'Alertes dans votre rayon'},
  'ob2_text': {'pt': 'Seja avisado quando um foco surgir perto de você ou das áreas que monitora.', 'en': 'Be warned when a hotspot appears near you or your monitored areas.', 'es': 'Recibe avisos cuando surja un foco cerca de ti o de tus áreas.', 'fr': "Soyez averti dès qu'un foyer apparaît près de vous ou de vos zones."},
  'ob3_title': {'pt': 'Você vira sensor', 'en': 'You become a sensor', 'es': 'Te conviertes en sensor', 'fr': 'Vous devenez capteur'},
  'ob3_text': {'pt': 'Reporte fogo e fumaça do solo. Seu registro complementa o satélite.', 'en': 'Report fire and smoke from the ground. Your input complements the satellite.', 'es': 'Reporta fuego y humo desde el suelo. Tu aporte complementa al satélite.', 'fr': 'Signalez feu et fumée au sol. Votre apport complète le satellite.'},
  'start': {'pt': 'Começar', 'en': 'Get started', 'es': 'Comenzar', 'fr': 'Commencer'},
  'next': {'pt': 'Próximo', 'en': 'Next', 'es': 'Siguiente', 'fr': 'Suivant'},
  'skip': {'pt': 'Pular', 'en': 'Skip', 'es': 'Saltar', 'fr': 'Passer'},
  // ---- Login ----
  'sign_in': {'pt': 'Entrar', 'en': 'Sign in', 'es': 'Entrar', 'fr': 'Connexion'},
  'create_account': {'pt': 'Criar conta', 'en': 'Create account', 'es': 'Crear cuenta', 'fr': 'Créer un compte'},
  'name': {'pt': 'Nome', 'en': 'Name', 'es': 'Nombre', 'fr': 'Nom'},
  'email': {'pt': 'E-mail', 'en': 'Email', 'es': 'Correo', 'fr': 'E-mail'},
  'password': {'pt': 'Senha', 'en': 'Password', 'es': 'Contraseña', 'fr': 'Mot de passe'},
  'profile': {'pt': 'Perfil', 'en': 'Profile', 'es': 'Perfil', 'fr': 'Profil'},
  'role_citizen': {'pt': 'Cidadão', 'en': 'Citizen', 'es': 'Ciudadano', 'fr': 'Citoyen'},
  'role_civil_defense': {'pt': 'Defesa Civil', 'en': 'Civil Defense', 'es': 'Protección Civil', 'fr': 'Protection civile'},
  'have_account': {'pt': 'Já tenho conta. Entrar', 'en': 'I have an account. Sign in', 'es': 'Ya tengo cuenta. Entrar', 'fr': "J'ai déjà un compte. Connexion"},
  'register_citizen_note': {
    'pt': 'O cadastro cria uma conta de cidadão. Agentes da Defesa Civil usam credenciais fornecidas.',
    'en': 'Sign-up creates a citizen account. Civil Defense agents use provided credentials.',
    'es': 'El registro crea una cuenta de ciudadano. Los agentes de Protección Civil usan credenciales asignadas.',
    'fr': "L'inscription crée un compte citoyen. Les agents de la Protection civile utilisent des identifiants fournis.",
  },
};
