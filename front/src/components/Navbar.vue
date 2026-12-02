<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import Searchbar from '@/components/Searchbar.vue'
import logoImage from '@/assets/images/logo.png'
import { clearAccessToken, getUsername, isAuthenticated } from '@/stores/auth'
import { clearFavorites } from '@/stores/favorites'

const router = useRouter()
const isScrolled = ref(false)
const authenticated = ref(isAuthenticated())
const username = ref(getUsername() || '')

function updateScrollState() {
  isScrolled.value = window.scrollY > 10
}

function logout() {
  clearAccessToken()
  clearFavorites()
  authenticated.value = false
  username.value = ''
  router.replace({ name: 'Login' })
}

onMounted(() => {
  updateScrollState()
  window.addEventListener('scroll', updateScrollState)
})

onUnmounted(() => {
  window.removeEventListener('scroll', updateScrollState)
})
</script>

<template>
  <nav
    class="fixed inset-x-0 top-0 z-[1000] flex min-h-28 w-full flex-wrap items-center justify-between gap-x-3 gap-y-2 px-3 py-2 transition-colors duration-300 sm:px-4 md:h-20 md:min-h-20 md:flex-nowrap md:gap-3 md:px-6 md:py-0 lg:px-10"
    :class="isScrolled ? 'bg-[#0b0a0d]' : 'bg-gradient-to-b from-black/70 to-transparent'"
    aria-label="Navegação principal"
  >
    <div class="flex h-12 min-w-0 shrink-0 items-center md:h-20 md:min-w-[120px]">
      <RouterLink :to="{ name: 'Home' }" aria-label="THAIFLIX - início">
        <img :src="logoImage" alt="THAIFLIX" class="block h-8 w-[100px] object-contain object-left sm:h-9 sm:w-[130px] md:h-10 md:w-auto" />
      </RouterLink>
    </div>

    <div class="order-3 w-full md:order-none md:flex md:min-w-[150px] md:flex-1 md:justify-center lg:max-w-[500px] lg:px-5">
      <Searchbar />
    </div>

    <div class="flex shrink-0 items-center justify-end gap-2 sm:gap-3 md:gap-2.5 lg:min-w-[150px] lg:gap-4 xl:gap-5">
      <RouterLink
        v-slot="{ isExactActive }"
        :to="{ name: 'Home' }"
        aria-label="Início"
      >
        <span
          class="relative flex items-center gap-2 whitespace-nowrap py-2 text-sm font-semibold transition-colors md:text-base"
          :class="isExactActive ? 'text-white after:absolute after:-bottom-1 after:left-0 after:h-0.5 after:w-full after:bg-white' : 'text-[#aaa] hover:text-white'"
        >
          <svg class="size-[18px]" viewBox="0 0 24 24" fill="none" aria-hidden="true">
            <path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-6v-7h-4v7H4a1 1 0 0 1-1-1z" stroke="currentColor" stroke-width="2" />
          </svg>
          <span class="hidden lg:inline">Início</span>
        </span>
      </RouterLink>

      <RouterLink
        v-slot="{ isExactActive }"
        :to="{ name: 'catalogo' }"
        aria-label="Catálogo"
      >
        <span
          class="relative flex items-center gap-2 whitespace-nowrap py-2 text-sm font-semibold transition-colors md:text-base"
          :class="isExactActive ? 'text-white after:absolute after:-bottom-1 after:left-0 after:h-0.5 after:w-full after:bg-white' : 'text-[#aaa] hover:text-white'"
        >
          <svg class="size-[18px]" viewBox="0 0 24 24" fill="none" aria-hidden="true">
            <rect x="3" y="3" width="8" height="8" rx="1" stroke="currentColor" stroke-width="2" />
            <rect x="13" y="3" width="8" height="8" rx="1" stroke="currentColor" stroke-width="2" />
            <rect x="3" y="13" width="8" height="8" rx="1" stroke="currentColor" stroke-width="2" />
            <rect x="13" y="13" width="8" height="8" rx="1" stroke="currentColor" stroke-width="2" />
          </svg>
          <span class="hidden lg:inline">Catálogo</span>
        </span>
      </RouterLink>

      <RouterLink
        v-slot="{ isExactActive }"
        :to="{ name: 'favoritos' }"
        aria-label="Favoritos"
      >
        <span
          class="relative flex items-center gap-2 whitespace-nowrap py-2 text-sm font-semibold transition-colors md:text-base"
          :class="isExactActive ? 'text-white after:absolute after:-bottom-1 after:left-0 after:h-0.5 after:w-full after:bg-white' : 'text-[#aaa] hover:text-white'"
        >
          <svg class="size-[18px]" viewBox="0 0 24 24" fill="none" aria-hidden="true">
            <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round" />
          </svg>
          <span class="hidden lg:inline">Favoritos</span>
        </span>
      </RouterLink>

      <div
        v-if="authenticated && username"
        class="flex max-w-10 min-w-0 items-center gap-2 rounded-full border border-white/10 bg-black/35 py-1 pl-1 pr-1 shadow-sm backdrop-blur-md transition hover:border-white/20 hover:bg-white/10 xl:max-w-[190px] xl:pr-3"
        :title="`Conectado como ${username}`"
        :aria-label="`Conta conectada: ${username}`"
      >
        <span class="relative flex size-8 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-[#f43f5e] to-[#991b1b] text-sm font-bold text-white shadow-inner">
          {{ username.slice(0, 1).toLocaleUpperCase() }}
          <span class="absolute bottom-0 right-0 size-2.5 rounded-full border-2 border-[#151515] bg-emerald-400" />
        </span>
        <span class="hidden min-w-0 flex-col leading-tight xl:flex">
          <span class="max-w-[120px] truncate text-sm font-semibold text-white">
            {{ username }}
          </span>
        </span>
      </div>

      <button
        v-if="authenticated"
        class="flex items-center gap-2 whitespace-nowrap rounded-md bg-[#555] p-2 text-sm font-semibold text-white transition hover:bg-[#777] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white xl:px-4 xl:py-2 xl:text-base"
        type="button"
        aria-label="Sair"
        @click="logout"
      >
        <svg class="size-[18px]" viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <path d="M10 17l5-5-5-5M15 12H3m9-8h6a3 3 0 0 1 3 3v10a3 3 0 0 1-3 3h-6" stroke="currentColor" stroke-width="2" />
        </svg>
        <span class="hidden xl:inline">Sair</span>
      </button>

      <RouterLink
        v-else
        class="flex items-center gap-2 whitespace-nowrap rounded-md bg-[#e50914] px-3 py-2 text-sm font-semibold text-white transition hover:bg-[#b00710] md:px-5 md:text-base"
        :to="{ name: 'Login' }"
      >
        Entrar
      </RouterLink>
    </div>
  </nav>
</template>