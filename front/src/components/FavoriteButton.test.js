import { mount } from '@vue/test-utils'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import FavoriteButton from './FavoriteButton.vue'
import { isFavorite, toggleFavorite } from '@/stores/favorites.js'

const movieId = 987654

describe('FavoriteButton', () => {
  beforeEach(() => {
    if (isFavorite(movieId)) toggleFavorite(movieId)
    localStorage.clear()
  })

  afterEach(() => {
    if (isFavorite(movieId)) toggleFavorite(movieId)
    localStorage.clear()
  })

  it('updates its accessible state when a movie is favorited', async () => {
    const wrapper = mount(FavoriteButton, {
      props: {
        movieId,
        movieTitle: 'Clube da Luta',
      },
    })
    const button = wrapper.get('button')

    expect(button.attributes('aria-pressed')).toBe('false')
    expect(button.attributes('aria-label')).toBe('Adicionar Clube da Luta aos favoritos')

    await button.trigger('click')

    expect(button.attributes('aria-pressed')).toBe('true')
    expect(button.attributes('aria-label')).toBe('Remover Clube da Luta dos favoritos')
    expect(isFavorite(movieId)).toBe(true)

    wrapper.unmount()
  })
})
