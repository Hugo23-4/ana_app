// Servicio estático que provee el directorio de recursos de ayuda profesional
// localizados por país. Los datos están embebidos en el cliente para que estén
// disponibles offline y no requieran ninguna llamada a servicios externos.
//
// Este servicio NO sustituye atención profesional. Es solo un directorio
// informativo con recursos verificables públicamente.

import '../../domain/entities/professional_resource.dart';

class ProfessionalResourcesService {
  ProfessionalResourcesService._();

  /// Devuelve los recursos para un código de país dado (ISO 3166-1 alpha-2).
  /// Si no hay recursos específicos para el país, devuelve recursos globales.
  static List<ProfessionalResource> getResourcesForCountry(String countryCode) {
    final upper = countryCode.toUpperCase();
    final specific =
        _allResources.where((r) => r.countryCode == upper).toList();
    final global =
        _allResources.where((r) => r.countryCode == 'GLOBAL').toList();
    return [...specific, ...global];
  }

  /// Devuelve todos los recursos disponibles.
  static List<ProfessionalResource> getAll() =>
      List.unmodifiable(_allResources);

  /// Busca recursos por término (nombre, descripción, tags).
  static List<ProfessionalResource> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return getAll();
    return _allResources.where((r) {
      return r.name.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  /// Filtra por categoría.
  static List<ProfessionalResource> byCategory(
    ResourceCategory category, {
    String? countryCode,
  }) {
    var list =
        countryCode != null
            ? getResourcesForCountry(countryCode)
            : _allResources;
    return list.where((r) => r.category == category).toList();
  }

  // ---------------------------------------------------------------------------
  // Datos del directorio (fuentes públicas verificables)
  // ---------------------------------------------------------------------------
  static const List<ProfessionalResource> _allResources = [
    // ── ESPAÑA ────────────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'es_telefono_esperanza',
      countryCode: 'ES',
      name: 'Teléfono de la Esperanza',
      phone: '717 003 717',
      website: 'https://www.telefonodelaesperanza.org',
      description:
          'Línea de atención emocional disponible las 24 horas. Apoyo en crisis '
          'emocionales, soledad y situaciones de riesgo. Confidencial y gratuita.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['crisis', 'suicidio', 'soledad', 'ansiedad', 'depresión'],
    ),
    ProfessionalResource(
      id: 'es_024',
      countryCode: 'ES',
      name: 'Línea 024 — Atención a conducta suicida',
      phone: '024',
      website: 'https://www.sanidad.gob.es/linea024',
      description:
          'Línea del Ministerio de Sanidad de España para la atención inmediata '
          'de personas con ideación suicida. Disponible las 24 horas, gratuita '
          'y confidencial.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['suicidio', 'crisis', 'emergencia'],
    ),
    ProfessionalResource(
      id: 'es_consejo_psicologos',
      countryCode: 'ES',
      name: 'Consejo General de la Psicología',
      website: 'https://www.cop.es',
      description:
          'Directorio oficial de psicólogos colegiados en España. Puedes buscar '
          'profesionales por especialidad, provincia y modalidad (presencial u online).',
      category: ResourceCategory.therapy,
      is24h: false,
      isFree: false,
      tags: ['psicólogo', 'terapia', 'directorio', 'profesional'],
    ),
    ProfessionalResource(
      id: 'es_sanidad_salud_mental',
      countryCode: 'ES',
      name: 'Red de Salud Mental Pública (SNS)',
      website: 'https://www.sanidad.gob.es/salud-mental',
      description:
          'Información sobre los servicios de salud mental del Sistema Nacional '
          'de Salud. Puedes acceder a través de tu médico de cabecera o centro '
          'de salud público.',
      category: ResourceCategory.mentalHealth,
      is24h: false,
      isFree: true,
      tags: ['salud mental', 'público', 'gratuito', 'atención primaria'],
    ),

    // ── MÉXICO ────────────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'mx_saptel',
      countryCode: 'MX',
      name: 'SAPTEL',
      phone: '55 5259-8121',
      website: 'https://www.saptel.org.mx',
      description:
          'Sistema de Atención Psicológica por Teléfono. Servicio de orientación '
          'emocional y en crisis, disponible las 24 horas, 365 días al año. '
          'Completamente gratuito y confidencial.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['crisis', 'suicidio', 'ansiedad', 'depresión', 'orientación'],
    ),
    ProfessionalResource(
      id: 'mx_linea_vida',
      countryCode: 'MX',
      name: 'LÍNEA DE LA VIDA — CONASAMA',
      phone: '800 911 2000',
      website: 'https://www.gob.mx/salud/conasama',
      description:
          'Línea del gobierno federal mexicano para orientación y canalización '
          'en salud mental, adicciones y crisis emocionales. Gratuita desde '
          'cualquier parte de México.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['crisis', 'adicciones', 'salud mental', 'gobierno'],
    ),
    ProfessionalResource(
      id: 'mx_colegio_psicologos',
      countryCode: 'MX',
      name: 'Sociedad Mexicana de Psicología',
      website: 'https://www.smpsicologia.com',
      description:
          'Directorio de psicólogos certificados en México. Busca profesionales '
          'por estado, especialidad o modalidad de atención.',
      category: ResourceCategory.therapy,
      is24h: false,
      isFree: false,
      tags: ['psicólogo', 'terapia', 'directorio', 'México'],
    ),

    // ── ARGENTINA ─────────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'ar_cac',
      countryCode: 'AR',
      name: 'Centro de Asistencia al Suicida (CAS)',
      phone: '135',
      website: 'https://www.asistenciaalsuicida.org.ar',
      description:
          'Atención inmediata a personas en situación de crisis suicida. '
          'Línea gratuita disponible las 24 horas. Voluntarios capacitados.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['suicidio', 'crisis', 'emergencia', 'Argentina'],
    ),
    ProfessionalResource(
      id: 'ar_fepra',
      countryCode: 'AR',
      name: 'Federación de Psicólogos de la República Argentina (FePRA)',
      website: 'https://fepra.org.ar',
      description:
          'Directorio y recursos de la federación de psicólogos argentina. '
          'Información sobre cómo acceder a atención psicológica.',
      category: ResourceCategory.therapy,
      is24h: false,
      isFree: false,
      tags: ['psicólogo', 'terapia', 'Argentina'],
    ),

    // ── COLOMBIA ──────────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'co_linea_106',
      countryCode: 'CO',
      name: 'Línea 106 — Salud Mental',
      phone: '106',
      website: 'https://www.minsalud.gov.co',
      description:
          'Línea de orientación en salud mental del gobierno de Colombia. '
          'Gratuita, disponible 24/7 desde Bogotá. Consulta disponibilidad '
          'en tu ciudad.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['crisis', 'salud mental', 'Colombia', 'gobierno'],
    ),

    // ── CHILE ─────────────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'cl_saludablemente',
      countryCode: 'CL',
      name: 'Saludablemente — MINSAL',
      phone: '600 360 7777',
      website: 'https://saludablemente.minsal.cl',
      description:
          'Plataforma del Ministerio de Salud de Chile con recursos de salud '
          'mental, orientación telefónica y derivación a servicios de salud.',
      category: ResourceCategory.mentalHealth,
      is24h: false,
      isFree: true,
      tags: ['salud mental', 'Chile', 'gobierno', 'orientación'],
    ),

    // ── ESTADOS UNIDOS ────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'us_988',
      countryCode: 'US',
      name: '988 Suicide & Crisis Lifeline',
      phone: '988',
      website: 'https://988lifeline.org',
      description:
          'US national crisis hotline available 24/7 by call, text or chat. '
          'Free and confidential support for people in distress.',
      category: ResourceCategory.crisisLine,
      is24h: true,
      isFree: true,
      tags: ['crisis', 'suicide', 'emergency', 'USA'],
    ),

    // ── GLOBAL ────────────────────────────────────────────────────────────────
    ProfessionalResource(
      id: 'global_findahelpline',
      countryCode: 'GLOBAL',
      name: 'Find A Helpline',
      website: 'https://findahelpline.com',
      description:
          'Directorio internacional de líneas de ayuda en salud mental y crisis. '
          'Cubre más de 70 países. Disponible en múltiples idiomas.',
      category: ResourceCategory.information,
      is24h: false,
      isFree: true,
      tags: ['internacional', 'directorio', 'líneas de ayuda', 'global'],
    ),
    ProfessionalResource(
      id: 'global_befrienders',
      countryCode: 'GLOBAL',
      name: 'Befrienders Worldwide',
      website: 'https://www.befrienders.org',
      description:
          'Red internacional de centros de escucha y apoyo emocional en crisis. '
          'Localiza el centro más cercano en tu país.',
      category: ResourceCategory.crisisLine,
      is24h: false,
      isFree: true,
      tags: ['internacional', 'crisis', 'escucha', 'global'],
    ),
    ProfessionalResource(
      id: 'global_who_mhgap',
      countryCode: 'GLOBAL',
      name: 'OMS — Salud Mental',
      website: 'https://www.who.int/es/health-topics/mental-health',
      description:
          'Recursos informativos de la Organización Mundial de la Salud sobre '
          'salud mental: guías, estadísticas y estrategias de autocuidado.',
      category: ResourceCategory.information,
      is24h: false,
      isFree: true,
      tags: ['OMS', 'información', 'global', 'autocuidado'],
    ),
  ];
}
