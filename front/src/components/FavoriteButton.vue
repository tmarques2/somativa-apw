<script setup>
import { computed, ref } from 'vue'
import { isFavorite, toggleFavorite } from '@/stores/favorites'

const props = defineProps({
  movieId: {
    type: [String, Number],
    required: true,
  },
  movieTitle: {
    type: String,
    default: 'este filme',
  },
})

const favorited = computed(() => isFavorite(props.movieId))
const isSubmitting = ref(false)
const error = ref('')

async function toggle() {
  error.value = ''
  isSubmitting.value = true
  try {
    await toggleFavorite(props.movieId)
  } catch (requestError) {
    console.error('Não foi possível atualizar os favoritos:', requestError)
    error.value = 'Não foi possível atualizar este favorito. Tente novamente.'
  } finally {
    isSubmitting.value = false
  }
}
</script>

<template>
  <div class="relative">
    <button
      class="flex size-11 items-center justify-center rounded-full border border-white/20 bg-black/70 text-white shadow-lg backdrop-blur transition hover:scale-110 hover:border-white/50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
      :class="favorited ? 'text-[#ff4d67]' : 'text-white'"
      type="button"
      :disabled="isSubmitting"
      :aria-busy="isSubmitting"
      :aria-label="favorited ? `Remover ${movieTitle} dos favoritos` : `Adicionar ${movieTitle} aos favoritos`"
      :aria-pressed="favorited"
      @click.stop="toggle"
    >
      <svg
        class="size-5 transition-transform"
        :class="favorited ? 'scale-110' : ''"
        viewBox="0 0 24 24"
        :fill="favorited ? 'currentColor' : 'none'"
        aria-hidden="true"
      >
        <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round" />
      </svg>
    </button>
    <p
      v-if="error"
      class="absolute right-0 top-full z-20 mt-2 w-52 rounded-lg bg-[#2c1215] px-3 py-2 text-xs text-red-100 shadow-lg"
      role="alert"
    >
      {{ error }}
    </p>
  </div>
</template>
