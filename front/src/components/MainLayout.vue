<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import Footer from '@/components/Footer.vue'
import Modal from '@/components/Modal.vue'
import Navbar from '@/components/Navbar.vue'
import { clearAccessToken, getAccessTokenExpiration } from '@/stores/auth'

const SESSION_WARNING_MS = 5 * 60 * 1000
const route = useRoute()
const router = useRouter()
const isSessionWarningOpen = ref(false)
let warningTimer
let expirationTimer

function redirectToLogin(reason) {
  clearAccessToken()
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

onMounted(checkSessionExpiration)

onUnmounted(() => {
  window.clearTimeout(warningTimer)
  window.clearTimeout(expirationTimer)
})
</script>

<template>
  <div class="flex min-h-screen flex-col bg-[#0b0a0d]">
    <Navbar />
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