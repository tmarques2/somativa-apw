<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import Footer from '@/components/Footer.vue'
import Modal from '@/components/Modal.vue'
import Navbar from '@/components/Navbar.vue'
import { clearAccessToken, getAccessTokenExpiration } from '@/stores/auth'
import { clearFavorites, loadFavorites } from '@/stores/favorites'

const SESSION_WARNING_MS = 5 * 60 * 1000
const route = useRoute()
const router = useRouter()
const isSessionWarningOpen = ref(false)
const favoritesError = ref('')
let warningTimer
let expirationTimer

function redirectToLogin(reason) {
  clearAccessToken()
  clearFavorites()
  isSessionWarningOpen.value = false
  router.replace({
    name: 'Login',
    query: {
      redirect: route.fullPath,
      [reason]: '1',
    },
  })
}

function checkSessionExpiration() {
  const expiresAt = getAccessTokenExpiration()
  if (!expiresAt) return

  const remainingMs = expiresAt - Date.now()
  if (remainingMs <= 0) {
    redirectToLogin('sessionExpired')
    return
  }

  if (remainingMs <= SESSION_WARNING_MS) {
    isSessionWarningOpen.value = true
  } else {
    warningTimer = window.setTimeout(() => {
      isSessionWarningOpen.value = true
    }, remainingMs - SESSION_WARNING_MS)
  }

  expirationTimer = window.setTimeout(() => {
    redirectToLogin('sessionExpired')
  }, remainingMs)
}

function requestLoginAgain() {
  redirectToLogin('relogin')
}

async function loadAccountFavorites() {
  favoritesError.value = ''
  try {
    await loadFavorites()
  } catch (error) {
    console.error('Não foi possível carregar os favoritos da conta:', error)
    favoritesError.value = 'Não foi possível carregar seus favoritos. Tente novamente.'
  }
}

onMounted(() => {
  checkSessionExpiration()
  loadAccountFavorites()
})

onUnmounted(() => {
  window.clearTimeout(warningTimer)
  window.clearTimeout(expirationTimer)
})
</script>

<template>
  <div class="flex min-h-screen flex-col bg-[#0b0a0d]">
    <Navbar />
    <div
      v-if="favoritesError"
      class="fixed left-1/2 top-28 z-[1100] flex -translate-x-1/2 items-center gap-3 rounded-xl border border-red-400/30 bg-[#2c1215] px-4 py-3 text-sm text-red-100 shadow-xl"
      role="alert"
    >
      <span>{{ favoritesError }}</span>
      <button class="font-bold underline" type="button" @click="loadAccountFavorites">
        Tentar novamente
      </button>
    </div>
    <main class="w-full flex-1">
      <RouterView />
    </main>
    <Footer />
    <Modal
      :is-open="isSessionWarningOpen"
      title="Sua sessão está acabando"
      type="confirm"
      confirm-text="Fazer login novamente"
      cancel-text="Continuar usando"
      confirm-class="danger"
      @close="isSessionWarningOpen = false"
      @confirm="requestLoginAgain"
    >
      Sua sessão expirará em breve. Deseja ir para a tela de login agora para entrar novamente?
    </Modal>
  </div>
</template>