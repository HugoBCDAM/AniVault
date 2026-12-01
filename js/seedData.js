/**
 * AniVault - Configuración Inicial Limpia y Sistema de Rangos Extensible
 * Catálogo vacío para inserción manual por el usuario.
 */
window.AniVault = window.AniVault || {};

// Lista extensible de rangos/títulos según la cantidad de animes guardados.
// Para ampliar en el futuro, simplemente añade más objetos ordenados por minAnimes.
const OTAKU_RANKS = [
  { minAnimes: 0, level: 1, title: 'Visitante del Portal' },
  { minAnimes: 1, level: 2, title: 'Aprendiz de Aldea' },
  { minAnimes: 3, level: 3, title: 'Genin Curioso' },
  { minAnimes: 5, level: 4, title: 'Aspirante a Cazador' },
  { minAnimes: 8, level: 5, title: 'Seguidor de Temporada' },
  { minAnimes: 12, level: 6, title: 'Explorador Isekai' },
  { minAnimes: 16, level: 7, title: 'Chunin de Archivo' },
  { minAnimes: 20, level: 8, title: 'Coleccionista Emergente' },
  { minAnimes: 25, level: 9, title: 'Viajero de Mundos' },
  { minAnimes: 30, level: 10, title: 'Guardián de Episodios' },
  { minAnimes: 38, level: 11, title: 'Jonin de la Bóveda' },
  { minAnimes: 46, level: 12, title: 'Cronista Shonen' },
  { minAnimes: 55, level: 13, title: 'Cazador Rango B' },
  { minAnimes: 65, level: 14, title: 'Estratega del Gremio' },
  { minAnimes: 75, level: 15, title: 'Veterano de Maratones' },
  { minAnimes: 90, level: 16, title: 'Maestro de Opening' },
  { minAnimes: 105, level: 17, title: 'Cazador Rango A' },
  { minAnimes: 120, level: 18, title: 'Sabio de Akihabara' },
  { minAnimes: 140, level: 19, title: 'Pilar de la Bóveda' },
  { minAnimes: 160, level: 20, title: 'Comandante Otaku' },
  { minAnimes: 185, level: 21, title: 'Cazador Rango S' },
  { minAnimes: 210, level: 22, title: 'Gran Alquimista de Animes' },
  { minAnimes: 240, level: 23, title: 'Caballero del Multiverso' },
  { minAnimes: 270, level: 24, title: 'Señor de las Temporadas' },
  { minAnimes: 300, level: 25, title: 'Emperador de los Cuatro Mares' },
  { minAnimes: 340, level: 26, title: 'Leyenda Shonen & Seinen' },
  { minAnimes: 380, level: 27, title: 'Monarca de las Sombras' },
  { minAnimes: 425, level: 28, title: 'Oráculo Supremo del Anime' },
  { minAnimes: 475, level: 29, title: 'Deidad del Catálogo' },
  { minAnimes: 550, level: 30, title: 'Kami-Sama de AniVault' }
];

function getRankProgress(animeCount = 0) {
  const count = Math.max(0, Number(animeCount) || 0);
  let currentIdx = 0;

  for (let i = 0; i < OTAKU_RANKS.length; i++) {
    if (count >= OTAKU_RANKS[i].minAnimes) {
      currentIdx = i;
    } else {
      break;
    }
  }

  const current = OTAKU_RANKS[currentIdx];
  const next = currentIdx < OTAKU_RANKS.length - 1 ? OTAKU_RANKS[currentIdx + 1] : null;

  let progressPercent = 100;
  let remaining = 0;
  if (next) {
    const span = Math.max(1, next.minAnimes - current.minAnimes);
    const gained = Math.max(0, count - current.minAnimes);
    progressPercent = Math.min(100, Math.round((gained / span) * 100));
    remaining = Math.max(0, next.minAnimes - count);
  }

  return {
    current,
    next,
    count,
    remaining,
    progressPercent,
    totalRanks: OTAKU_RANKS.length,
    formattedLabel: `Nivel ${current.level} · ${current.title}`
  };
}

window.AniVault.seedData = {
  SEED_ANIMES: [],
  OTAKU_RANKS,
  getRankProgress,

  DEFAULT_USER: {
    username: 'Mi Perfil',
    email: '',
    avatarUrl: '',
    levelTitle: `Nivel ${OTAKU_RANKS[0].level} · ${OTAKU_RANKS[0].title}`,
    isGoogleConnected: false,
    lastSync: null
  }
};
