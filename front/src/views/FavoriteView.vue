<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import LoadingScreen from '@/components/LoadingScreen.vue'
import MovieGrid from '@/components/MovieGrid.vue'
import api from '@/services/api'
import { useFavorites } from '@/stores/favorites'

const router = useRouter()
const { favoriteIds } = useFavorites()
const movies = ref([])
const isLoading = ref(true)
const error = ref('')

const favoriteMovies = computed(() => {
  const ids = new Set(favoriteIds.value)
  return movies.value.filter((movie) => ids.has(String(movie.id ?? movie.id_filme)))
})

async function loadMovies() {
  isLoading.value = true
  error.value = ''

  try {
    const { data } = await api.get('filmes/')

    if (!Array.isArray(data)) {
      throw new TypeError('A API retornou dados inválidos para os filmes.')
    }

    movies.value = data
  } catch (loadError) {
    console.error('Erro ao carregar filmes favoritos:', loadError)
    error.value = 'Não foi possível carregar seus favoritos. Tente novamente.'
  } finally {
    isLoading.value = false
  }
}

onMounted(loadMovies)
</script>

<template>
  <main class="min-h-screen bg-[#0b0a0d] px-4 pb-16 pt-32 text-white sm:px-[5%] md:pt-28">
    <section class="mx-auto w-full max-w-[1400px]">
      <header class="mb-8">
        <p class="mb-2 text-sm font-semibold uppercase tracking-[0.2em] text-[#ff555d]">Minha coleção</p>
        <h1 class="text-3xl font-bold sm:text-4xl">Seus filmes favoritos</h1>
        <p class="mt-3 text-neutral-400">
          {{ favoriteMovies.length }} {{ favoriteMovies.length === 1 ? 'filme salvo' : 'filmes salvos' }}
        </p>
      </header>

      <LoadingScreen v-if="isLoading" />
      <p v-else-if="error" class="py-12 text-center text-red-300" role="alert">
        {{ error }}
      </p>
      <div
        v-else-if="favoriteMovies.length === 0"
        class="rounded-2xl border border-white/10 bg-[#111115] px-6 py-14 text-center"
      >
        <div class="mx-auto mb-5 flex size-16 items-center justify-center rounded-full bg-[#e50914]/10 text-[#e50914]">
          <svg class="size-8" viewBox="0 0 24 24" fill="none" aria-hidden="true">
            <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round" />
          </svg>
        </div>
        <h2 class="text-xl font-bold">Sua lista ainda está vazia</h2>
        <p class="mx-auto mt-3 max-w-md text-neutral-400">
          Toque no coração de um pôster para guardar aqui os filmes que você quer assistir.
        </p>
        <button
          class="mt-7 rounded-xl bg-gradient-to-r from-[#e50914] to-[#b20710] px-6 py-3 font-bold text-white transition hover:brightness-110 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
          type="button"
          @click="router.push({ name: 'catalogo' })"
        >
          Explorar catálogo
        </button>
      </div>
      <MovieGrid v-else :movies="favoriteMovies" />
    </section>
  </main>
</template>