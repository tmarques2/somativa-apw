import batmanBackdrop from '@/assets/images/banner-batman.jpg'
import batmanPoster from '@/assets/images/poster-batman.jpg'
import matrixBackdrop from '@/assets/images/matrix.jpg'
import malevolaBackdrop from '@/assets/images/banner_malevola.jpg'
import crepusculoPoster from '@/assets/images/crepusculo-poster.jpg'
import dunePoster from '@/assets/images/poster-duna.jpg'
import interstellarPoster from '@/assets/images/interstelar-poster.jpg'
import jokerPoster from '@/assets/images/joker-poster.jpg'
import matrixPoster from '@/assets/images/poster_matrix.svg'
import malevolaPoster from '@/assets/images/poster_malevola.jpg'
import avengersPoster from '@/assets/images/poster-vingadores.jpg'
import inceptionPoster from '@/assets/images/poster_origem.svg'
import godfatherPoster from '@/assets/images/poster_chefao.jpg'
import fightClubPoster from '@/assets/images/poster_clube_luta.jpg'
import forrestGumpPoster from '@/assets/images/ForrestGumpPoster.jpg'

const localPosters = {
  'poster-batman.jpg': batmanPoster,
  'poster_malevola.jpg': malevolaPoster,
  'poster_matrix.svg': matrixPoster,
  'interstelar-poster.jpg': interstellarPoster,
  'joker-poster.jpg': jokerPoster,
  'poster-duna.jpg': dunePoster,
  'poster-vingadores.jpg': avengersPoster,
  'crepusculo-poster.jpg': crepusculoPoster,
  'poster_origem.svg': inceptionPoster,
  'poster_chefao.jpg': godfatherPoster,
  'poster_clube_luta.jpg': fightClubPoster,
  'ForrestGumpPoster.jpg': forrestGumpPoster,
}

const localBackdrops = {
  'poster-batman.jpg': batmanBackdrop,
  'poster_malevola.jpg': malevolaBackdrop,
  'poster_matrix.svg': matrixBackdrop,
}

export function resolveMovieImage(image) {
  if (typeof image !== 'string' || !image.trim()) return ''

  const imagePath = image.trim()
  const filename = imagePath.split('/').pop()

  return localPosters[filename] || imagePath
}

export function resolveMovieBackdrop(image) {
  if (typeof image !== 'string' || !image.trim()) return ''

  const imagePath = image.trim()
  const filename = imagePath.split('/').pop()

  return localBackdrops[filename] || resolveMovieImage(imagePath)
}
