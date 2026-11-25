import { ref } from 'vue'

const FAVORITES_KEY = 'thaiflix-favorites'

function readFavoriteIds() {
  try {
    const storedIds = JSON.parse(localStorage.getItem(FAVORITES_KEY) || '[]')

    if (!Array.isArray(storedIds)) {
      throw new TypeError('A lista de favoritos salva não é válida.')
    }

    return storedIds
      .filter((id) => typeof id === 'string' || typeof id === 'number')
      .map(String)
  } catch (error) {
    console.error('Não foi possível carregar os favoritos salvos:', error)
    return []
  }
}

const favoriteIds = ref(readFavoriteIds())

function saveFavoriteIds(ids) {
  localStorage.setItem(FAVORITES_KEY, JSON.stringify(ids))
}

export function isFavorite(movieId) {
  return movieId !== undefined && movieId !== null
    && favoriteIds.value.includes(String(movieId))
}

export function toggleFavorite(movieId) {
  if (movieId === undefined || movieId === null) {
    throw new TypeError('Não é possível favoritar um filme sem identificador.')
  }

  const normalizedId = String(movieId)
  const updatedIds = isFavorite(normalizedId)
    ? favoriteIds.value.filter((id) => id !== normalizedId)
    : [...favoriteIds.value, normalizedId]

  saveFavoriteIds(updatedIds)
  favoriteIds.value = updatedIds
}

export function useFavorites() {
  return { favoriteIds }
}
