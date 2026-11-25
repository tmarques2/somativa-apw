import { describe, expect, it } from 'vitest'
import godfatherPoster from '@/assets/images/poster_chefao.jpg'
import { resolveMovieBackdrop, resolveMovieImage } from './movieImage.js'

describe('movie image utilities', () => {
  it('resolves a local poster by filename', () => {
    expect(resolveMovieImage('posters/poster_chefao.jpg')).toBe(godfatherPoster)
  })

  it('preserves remote image URLs', () => {
    const url = 'https://example.com/poster.jpg'

    expect(resolveMovieImage(url)).toBe(url)
  })

  it('returns an empty string when the image is missing', () => {
    expect(resolveMovieImage('')).toBe('')
    expect(resolveMovieBackdrop(null)).toBe('')
  })
})
