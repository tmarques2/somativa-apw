<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import FavoriteButton from '@/components/FavoriteButton.vue'
import LoadingScreen from '@/components/LoadingScreen.vue'
import api from '@/services/api'
import { resolveMovieBackdrop, resolveMovieImage } from '@/utils/movieImage'

const route = useRoute()
const movie = ref(null)
const genres = ref([])
const isLoading = ref(true)
const error = ref('')

const movieId = computed(() => {
  const value = route.query.id
  return typeof value === 'string' ? value : ''
})

const movieGenres = computed(() => {
  if (!movie.value || !Array.isArray(movie.value.genero)) return []

  return movie.value.genero
    .map((id) => genres.value.find((genre) => genre.id === id)?.nome)
    .filter(Boolean)
})

async function loadMovie(id) {
  movie.value = null
  genres.value = []
  error.value = ''

  if (!id) {
    error.value = 'Selecione um filme no catálogo para ver os detalhes.'
    isLoading.value = false
    return
  }

  isLoading.value = true

  try {
    const [movieResponse, genresResponse] = await Promise.all([
      api.get(`filmes/${encodeURIComponent(id)}/`),
      api.get('generos/'),
    ])

    if (!movieResponse.data || !Array.isArray(genresResponse.data)) {
      throw new TypeError('A API retornou dados inválidos para o filme.')
    }

    movie.value = movieResponse.data
    genres.value = genresResponse.data
  } catch (loadError) {
    console.error('Erro ao carregar detalhes do filme:', loadError)
    error.value = loadError.response?.status === 404
      ? 'Filme não encontrado.'
      : 'Não foi possível carregar os detalhes do filme.'
  } finally {
    isLoading.value = false
  }
}

watch(movieId, loadMovie, { immediate: true })
</script>

<template>
  <LoadingScreen v-if="isLoading" />

  <main
    v-else-if="error"
    class="flex min-h-screen items-center justify-center bg-[#0d0d0d] px-6 pt-24 text-center text-[#e0e0e0]"
  >
    <div>
      <h1 class="mb-6 text-2xl font-bold text-red-500">{{ error }}</h1>
      <RouterLink
        class="text-[#aaa] transition hover:text-red-500 hover:underline"
        :to="{ name: 'catalogo' }"
      >
        Voltar ao Catálogo
      </RouterLink>
    </div>
  </main>

  <main v-else class="min-h-screen overflow-hidden bg-[#141414] text-white">
    <section class="relative isolate flex min-h-[calc(100svh-5rem)] items-center overflow-hidden">
      <img
        :src="resolveMovieBackdrop(movie.imagem)"
        alt=""
        aria-hidden="true"
        class="absolute inset-0 z-[-2] h-full w-full scale-105 object-cover object-[center_30%] opacity-60 blur-[2px]"
      />
      <div class="absolute inset-0 z-[-1] bg-gradient-to-r from-[#141414] via-[#141414]/75 to-[#141414]/20" />
      <div class="absolute inset-0 z-[-1] bg-gradient-to-t from-[#141414] via-transparent to-black/30" />

      <div class="mx-auto grid w-full max-w-[1440px] grid-cols-1 items-start gap-6 px-4 pb-12 pt-32 sm:px-8 sm:pt-28 lg:grid-cols-[minmax(0,1fr)_300px] lg:items-center lg:gap-12 lg:px-20 lg:pb-16">
        <div class="max-w-3xl">
          <p class="mb-4 text-sm font-bold uppercase tracking-[0.3em] text-[#e50914]">
            Filme
          </p>
          <h1 class="break-words text-3xl font-black leading-tight drop-shadow-lg sm:text-5xl lg:text-6xl">
            {{ movie.titulo }}
          </h1>

          <div class="mt-5 flex flex-wrap items-center gap-x-3 gap-y-2 text-sm text-neutral-300 sm:text-base">
            <span v-if="movie.ano_lancamento">{{ movie.ano_lancamento }}</span>
            <span v-if="movie.ano_lancamento" aria-hidden="true">·</span>
            <span>Detalhes e sinopse</span>
          </div>

          <div class="mt-5 flex flex-wrap gap-2">
            <span
              v-for="genre in movieGenres"
              :key="genre"
              class="rounded-full border border-white/20 bg-black/30 px-3 py-1 text-sm text-neutral-200"
            >
              {{ genre }}
            </span>
            <span v-if="movieGenres.length === 0" class="text-sm text-neutral-300">
              Gênero não informado
            </span>
          </div>

          <p class="mt-5 max-w-2xl text-base leading-7 text-neutral-200 sm:mt-7 sm:text-lg sm:leading-8">
            {{ movie.sinopse || 'Sinopse não disponível.' }}
          </p>

          <div class="mt-6 flex flex-wrap items-center gap-3 sm:mt-8">
            <RouterLink
              class="inline-flex min-h-12 items-center gap-2 rounded-md bg-white px-4 py-3 text-sm font-bold text-[#141414] transition hover:bg-neutral-200 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-white sm:gap-3 sm:px-6 sm:text-base"
              :to="{ name: 'catalogo' }"
            >
              <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                <path d="m15 18-6-6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
              </svg>
              Voltar ao catálogo
            </RouterLink>
            <FavoriteButton
              :movie-id="movie.id ?? movie.id_filme"
              :movie-title="movie.titulo"
            />
          </div>
        </div>

        <div class="order-first mx-auto mb-2 flex w-full justify-center sm:order-first lg:order-none lg:mb-0 lg:w-[300px] lg:justify-self-end">
          <img
            :src="resolveMovieImage(movie.imagem)"
            :alt="`Pôster de ${movie.titulo}`"
            class="max-h-[32vh] w-[min(48vw,180px)] rounded-md object-contain shadow-2xl shadow-black/60 sm:max-h-[min(55vh,600px)] sm:w-[180px] lg:max-h-[min(65vh,680px)] lg:w-full"
          />
        </div>
      </div>
    </section>

    <section class="mx-auto grid w-full max-w-[1440px] gap-8 border-t border-white/10 px-6 py-8 sm:px-12 md:grid-cols-[180px_minmax(0,1fr)] lg:px-20">
      <h2 class="text-sm font-bold uppercase tracking-[0.2em] text-neutral-400">
        Sobre o filme
      </h2>
      <div class="flex flex-col gap-5">
        <div>
          <h3 class="mb-2 text-sm font-semibold text-neutral-400">Gêneros</h3>
          <p class="text-neutral-200">
            {{ movieGenres.length ? movieGenres.join(', ') : 'Não informado' }}
          </p>
        </div>
        <div v-if="movie.ano_lancamento">
          <h3 class="mb-2 text-sm font-semibold text-neutral-400">Ano de lançamento</h3>
          <p class="text-neutral-200">{{ movie.ano_lancamento }}</p>
        </div>
      </div>
    </section>
  </main>
</template>