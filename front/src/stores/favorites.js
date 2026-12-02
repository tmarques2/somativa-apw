import { ref } from 'vue'
import api from '@/services/api'

const favoriteIds = ref([])
const favoriteRecords = ref({})
let favoritesRevision = 0

export function isFavorite(movieId) {
  return movieId !== undefined && movieId !== null
    && favoriteIds.value.includes(String(movieId))
}

export async function loadFavorites() {
  const revision = favoritesRevision
  const { data } = await api.get('favoritos/')
  if (!Array.isArray(data)) {
    throw new TypeError('A API retornou uma lista de favoritos inválida.')
  }

  const records = {}
  for (const favorite of data) {
    if (favorite.id === undefined || favorite.filme === undefined) {
      throw new TypeError('A API retornou um favorito sem identificadores.')
    }
    records[String(favorite.filme)] = favorite.id
  }

  if (revision !== favoritesRevision) return
  favoriteRecords.value = records
  favoriteIds.value = Object.keys(records)
}

export async function toggleFavorite(movieId) {
  if (movieId === undefined || movieId === null) {
    throw new TypeError('Não é possível favoritar um filme sem identificador.')
  }

  const normalizedId = String(movieId)
  const favoriteRecordId = favoriteRecords.value[normalizedId]
  if (favoriteRecordId !== undefined) {
    await api.delete(`favoritos/${favoriteRecordId}/`)
    favoritesRevision += 1
    const records = { ...favoriteRecords.value }
    delete records[normalizedId]
    favoriteRecords.value = records
    favoriteIds.value = favoriteIds.value.filter((id) => id !== normalizedId)
    return
  }

  const { data } = await api.post('favoritos/', { filme: movieId })
  if (data.filme === undefined || data.id === undefined) {
    throw new TypeError('A API retornou um favorito inválido.')
  }

  favoritesRevision += 1
  favoriteRecords.value = {
    ...favoriteRecords.value,
    [String(data.filme)]: data.id,
  }
  favoriteIds.value = Object.keys(favoriteRecords.value)
}

export function clearFavorites() {
  favoritesRevision += 1
  favoriteRecords.value = {}
  favoriteIds.value = []
}

export function useFavorites() {
  return { favoriteIds }
}
