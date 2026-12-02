import { flushPromises, mount } from '@vue/test-utils'
import { beforeEach, describe, expect, it, vi } from 'vitest'
import FavoriteButton from './FavoriteButton.vue'
import api from '@/services/api'
import { clearFavorites, isFavorite } from '@/stores/favorites.js'

vi.mock('@/services/api', () => ({
  default: {
    get: vi.fn(),
    post: vi.fn(),
    delete: vi.fn(),
  },
}))

const movieId = 987654

describe('FavoriteButton', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    clearFavorites()
    api.post.mockResolvedValue({ data: { id: 35, filme: movieId } })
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
    await flushPromises()

    expect(button.attributes('aria-pressed')).toBe('true')
    expect(button.attributes('aria-label')).toBe('Remover Clube da Luta dos favoritos')
    expect(isFavorite(movieId)).toBe(true)
    expect(api.post).toHaveBeenCalledWith('favoritos/', { filme: movieId })

    wrapper.unmount()
  })

  it('announces a failed favorite update without changing its state', async () => {
    api.post.mockRejectedValue(new Error('offline'))
    const wrapper = mount(FavoriteButton, {
      props: { movieId, movieTitle: 'Clube da Luta' },
    })

    await wrapper.get('button').trigger('click')
    await flushPromises()

    expect(isFavorite(movieId)).toBe(false)
    expect(wrapper.get('[role="alert"]').text()).toContain('Não foi possível')
  })
})
