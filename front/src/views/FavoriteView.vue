<script setup>
import { useRouter } from 'vue-router'

const router = useRouter()
</script>

<template>
  <main class="flex min-h-screen items-center justify-center bg-[#0b0a0d] px-6 pb-16 pt-28 text-white">
    <section class="w-full max-w-2xl rounded-2xl border border-white/10 bg-[#111115] p-8 text-center shadow-2xl sm:p-12">
      <div class="mx-auto mb-6 flex size-16 items-center justify-center rounded-full bg-[#e50914]/10 text-[#e50914]">
        <svg class="size-8" viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round" />
        </svg>
      </div>
      <p class="mb-2 text-sm font-semibold uppercase tracking-[0.2em] text-[#ff555d]">Minha coleção</p>
      <h1 class="text-3xl font-bold">Favoritos</h1>
      <p class="mt-4 leading-relaxed text-neutral-400">
        A lista de favoritos ainda não está conectada ao recurso de salvar filmes. Você pode voltar ao catálogo para continuar explorando.
      </p>
      <button
        class="mt-8 rounded-xl bg-gradient-to-r from-[#e50914] to-[#b20710] px-6 py-3 font-bold text-white transition hover:brightness-110 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
        type="button"
        @click="router.push({ name: 'catalogo' })"
      >
        Explorar catálogo
      </button>
    </section>
  </main>
</template>