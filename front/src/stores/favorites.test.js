import { beforeEach, describe, expect, it, vi } from 'vitest'
import api from '@/services/api'
import {
  clearFavorites,
  isFavorite,
  loadFavorites,
  toggleFavorite,
} from './favorites.js'

vi.mock('@/services/api', () => ({
  default: {
    get: vi.fn(),
    post: vi.fn(),
    delete: vi.fn(),
  },
}))

describe('favorites store', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    clearFavorites()
  })

  it('loads account favorites from the API', async () => {
    api.get.mockResolvedValue({
      data: [
        { id: 21, filme: 12 },
        { id: 22, filme: 13 },
      ],
    })

    await loadFavorites()

    expect(api.get).toHaveBeenCalledWith('favoritos/')
    expect(isFavorite('12')).toBe(true)
    expect(isFavorite(13)).toBe(true)
  })

  it('creates and deletes a favorite through the API', async () => {
    api.post.mockResolvedValue({ data: { id: 31, filme: 12 } })
    api.delete.mockResolvedValue({})

    await toggleFavorite(12)
    expect(api.post).toHaveBeenCalledWith('favoritos/', { filme: 12 })
    expect(isFavorite('12')).toBe(true)

    await toggleFavorite('12')
    expect(api.delete).toHaveBeenCalledWith('favoritos/31/')
    expect(isFavorite(12)).toBe(false)
  })

  it('does not let a stale load overwrite a newer favorite change', async () => {
    let resolveFavorites
    api.get.mockReturnValue(new Promise((resolve) => {
      resolveFavorites = resolve
    }))
    api.post.mockResolvedValue({ data: { id: 41, filme: 12 } })

    const loading = loadFavorites()
    await toggleFavorite(12)
    resolveFavorites({ data: [] })
    await loading

    expect(isFavorite(12)).toBe(true)
  })

  it('rejects invalid IDs and malformed API data', async () => {
    await expect(toggleFavorite(null)).rejects.toThrow(TypeError)

    api.get.mockResolvedValue({ data: { results: [] } })
    await expect(loadFavorites()).rejects.toThrow(TypeError)
  })
})
