<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import BannerCarousel from '@/components/BannerCarousel.vue'
import GenreFilter from '@/components/GenreFilter.vue'
import LoadingScreen from '@/components/LoadingScreen.vue'
import MovieGrid from '@/components/MovieGrid.vue'
import api from '@/services/api'

const route = useRoute()
const allMovies = ref([])
const genres = ref([])
const activeGenre = ref('Todos')
const isLoading = ref(true)
const error = ref('')

const searchTerm = computed(() => (
  typeof route.query.search === 'string' ? route.query.search.trim() : ''
))

const genreOptions = computed(() => [
  'Todos',
  ...genres.value.map((genre) => genre.nome),
])

const filteredMovies = computed(() => {
  const query = searchTerm.value.toLocaleLowerCase('pt-BR')
  const selectedGenre = genres.value.find((genre) => genre.nome === activeGenre.value)

  return allMovies.value.filter((movie) => {
    const matchesSearch = !query
      || (movie.titulo || '').toLocaleLowerCase('pt-BR').includes(query)
    const matchesGenre = activeGenre.value === 'Todos'
      || (selectedGenre && Array.isArray(movie.genero) && movie.genero.includes(selectedGenre.id))

    return matchesSearch && matchesGenre
  })
})

async function loadCatalog() {
  isLoading.value = true
  error.value = ''

  try {
    const [moviesResponse, genresResponse] = await Promise.all([
      api.get('filmes/'),
      api.get('generos/'),
    ])

    if (!Array.isArray(moviesResponse.data) || !Array.isArray(genresResponse.data)) {
      throw new TypeError('A API retornou dados inválidos para o catálogo.')
    }

    allMovies.value = moviesResponse.data
    genres.value = genresResponse.data
  } catch (loadError) {
    console.error('Erro ao carregar catálogo:', loadError)
    error.value = 'Não foi possível carregar o catálogo. Tente novamente.'
  } finally {
    isLoading.value = false
  }
}

onMounted(loadCatalog)
</script>

<template>
  <main class="min-h-screen bg-[#0b0a0d] px-3 pb-12 pt-32 text-white sm:px-[2.5%] md:pt-24">
    <div class="mx-auto w-full max-w-[1400px]">
      <BannerCarousel />

      <GenreFilter
        :genres="genreOptions"
        :active-genre="activeGenre"
        @select-genre="activeGenre = $event"
      />

      <LoadingScreen v-if="isLoading" />
      <p v-else-if="error" class="py-12 text-center text-red-300" role="alert">
        {{ error }}
      </p>
      <p v-else-if="filteredMovies.length === 0" class="py-12 text-center text-neutral-300">
        {{ searchTerm ? `Nenhum filme encontrado para "${searchTerm}".` : 'Nenhum filme encontrado.' }}
      </p>
      <MovieGrid v-else :movies="filteredMovies" />
    </div>
  </main>
</template>
