import { beforeEach, describe, expect, it, vi } from 'vitest'

describe('favorites store', () => {
  beforeEach(() => {
    localStorage.clear()
    vi.resetModules()
  })

  it('adds and removes a favorite while persisting its id', async () => {
    const { isFavorite, toggleFavorite } = await import('./favorites.js')

    toggleFavorite(12)
    expect(isFavorite('12')).toBe(true)
    expect(JSON.parse(localStorage.getItem('thaiflix-favorites'))).toEqual(['12'])

    toggleFavorite('12')
    expect(isFavorite(12)).toBe(false)
    expect(JSON.parse(localStorage.getItem('thaiflix-favorites'))).toEqual([])
  })

  it('loads saved ids and normalizes them to strings', async () => {
    localStorage.setItem('thaiflix-favorites', JSON.stringify([12, '13']))
    const { isFavorite } = await import('./favorites.js')

    expect(isFavorite('12')).toBe(true)
    expect(isFavorite(13)).toBe(true)
  })

  it('rejects a movie without an id', async () => {
    const { toggleFavorite } = await import('./favorites.js')

    expect(() => toggleFavorite(null)).toThrow(TypeError)
  })
})
