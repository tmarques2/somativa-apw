<script setup>
import { nextTick, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import api from '@/services/api'

const route = useRoute()
const router = useRouter()
const searchTerm = ref('')
const suggestions = ref([])
const isSearching = ref(false)
const searchError = ref('')
const activeIndex = ref(-1)
const listElement = ref(null)
const isDismissed = ref(false)

watch(
  () => route.query.search,
  (value) => {
    searchTerm.value = typeof value === 'string' ? value : ''
  },
  { immediate: true },
)

watch(searchTerm, (value, _, onCleanup) => {
  const query = value.trim()
  const controller = new AbortController()
  let timer

  suggestions.value = []
  activeIndex.value = -1
  searchError.value = ''
  isDismissed.value = false

  if (query.length < 2) {
    isSearching.value = false
    return
  }

  isSearching.value = true
  timer = window.setTimeout(async () => {
    try {
      const { data } = await api.get('filmes/', { signal: controller.signal })
      if (!Array.isArray(data)) {
        throw new TypeError('A resposta da API não contém uma lista de filmes.')
      }

      const normalizedQuery = query.toLocaleLowerCase('pt-BR')
      suggestions.value = data
        .filter((movie) => (movie.titulo || movie.title || '').toLocaleLowerCase('pt-BR').includes(normalizedQuery))
        .slice(0, 5)
    } catch (error) {
      if (controller.signal.aborted) return
      console.error('Erro ao buscar sugestões de filmes:', error)
      searchError.value = 'Não foi possível carregar sugestões.'
    } finally {
      if (!controller.signal.aborted) isSearching.value = false
    }
  }, 300)

  onCleanup(() => {
    window.clearTimeout(timer)
    controller.abort()
  })
})

watch(activeIndex, async () => {
  await nextTick()
  listElement.value
    ?.querySelector('[aria-selected="true"]')
    ?.scrollIntoView({ block: 'nearest' })
})

function submitSearch() {
  const term = searchTerm.value.trim()
  suggestions.value = []
  activeIndex.value = -1
  isDismissed.value = true
  router.push({
    name: 'catalogo',
    query: term ? { search: term } : {},
  })
}

function selectSuggestion(movie) {
  const id = movie.id ?? movie.id_filme
  if (id == null) return

  searchTerm.value = ''
  suggestions.value = []
  activeIndex.value = -1
  isDismissed.value = true
  router.push({ name: 'detalhes', query: { id } })
}

function clearSearch() {
  searchTerm.value = ''
  suggestions.value = []
  activeIndex.value = -1
  isDismissed.value = true
  router.push({ name: 'catalogo' })
}

function handleKeyDown(event) {
  if (event.key === 'Escape') {
    suggestions.value = []
    searchError.value = ''
    isSearching.value = false
    isDismissed.value = true
    activeIndex.value = -1
    return
  }

  if (!suggestions.value.length) return

  if (event.key === 'ArrowDown') {
    event.preventDefault()
    activeIndex.value = (activeIndex.value + 1) % suggestions.value.length
  } else if (event.key === 'ArrowUp') {
    event.preventDefault()
    activeIndex.value = (activeIndex.value - 1 + suggestions.value.length) % suggestions.value.length
  } else if (event.key === 'Enter' && activeIndex.value >= 0) {
    event.preventDefault()
    selectSuggestion(suggestions.value[activeIndex.value])
  }
}
</script>

<template>
  <div class="relative w-[90%]">
    <form
      class="flex w-full items-center rounded-full border-2 border-transparent bg-white/[0.15] px-2.5 py-2 transition focus-within:border-[#e50914] focus-within:bg-white/20"
      role="search"
      @submit.prevent="submitSearch"
    >
      <button
        class="mr-2.5 flex shrink-0 cursor-pointer items-center justify-center text-[#ccc] transition hover:text-white"
        type="submit"
        aria-label="Buscar"
      >
        <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <circle cx="10.8" cy="10.8" r="6.8" stroke="currentColor" stroke-width="2" />
          <path d="m16 16 5 5" stroke="currentColor" stroke-width="2" />
        </svg>
      </button>

      <input
        v-model="searchTerm"
        class="w-full border-0 bg-transparent text-[0.9rem] text-white outline-none placeholder:text-[#ccc]"
        type="search"
        placeholder="Buscar filmes"
        aria-label="Buscar filmes"
        autocomplete="off"
        @keydown="handleKeyDown"
      />

      <button
        v-if="searchTerm"
        class="ml-2 flex shrink-0 cursor-pointer items-center justify-center text-[#ccc] transition hover:text-white"
        type="button"
        aria-label="Limpar busca"
        @click="clearSearch"
      >
        <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <path d="m6 6 12 12M18 6 6 18" stroke="currentColor" stroke-width="2" />
        </svg>
      </button>
    </form>

    <ul
      v-if="!isDismissed && (suggestions.length || isSearching || searchError)"
      ref="listElement"
      class="absolute left-0 right-0 top-full z-[1001] m-0 max-h-[400px] list-none overflow-y-auto rounded-b-lg border border-t-0 border-[#333] bg-[#1a1a1a] p-0 shadow-xl"
      aria-label="Sugestões de filmes"
    >
      <li v-if="isSearching && !suggestions.length" class="p-[15px] text-center italic text-[#888]">
        Buscando...
      </li>
      <li v-else-if="searchError" class="p-[15px] text-center text-sm text-red-300" role="alert">
        {{ searchError }}
      </li>
      <li
        v-for="(movie, index) in suggestions"
        :key="movie.id ?? movie.id_filme"
      >
        <button
          class="flex w-full items-center gap-3 px-[15px] py-2.5 text-left text-white transition hover:bg-[#333]"
          :class="{ 'bg-[#333]': index === activeIndex }"
          type="button"
          :aria-selected="index === activeIndex"
          @mousedown.prevent="selectSuggestion(movie)"
        >
          <img
            :src="movie.imagem || movie.poster"
            :alt="movie.titulo || movie.title"
            class="h-[60px] w-10 shrink-0 rounded object-cover"
          />
          <span class="text-[0.95rem] font-medium leading-snug">
            {{ movie.titulo || movie.title }}
            <span v-if="movie.ano_lancamento || movie.ano">
              ({{ movie.ano_lancamento || movie.ano }})
            </span>
          </span>
        </button>
      </li>
    </ul>
  </div>
</template>