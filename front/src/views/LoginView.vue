<template>
    <main class="relative isolate flex min-h-screen items-center overflow-hidden bg-[#08080b] text-white">
        <img :src="backgroundImage" alt="" aria-hidden="true"
            class="absolute inset-0 h-full w-full object-cover opacity-60" />
        <div class="absolute inset-0 bg-gradient-to-r from-[#08080b] via-[#08080b]/80 to-[#08080b]/55"></div>
        <div class="absolute inset-0 bg-gradient-to-t from-[#08080b]/50 via-transparent to-[#08080b]/20"></div>
        <div class="absolute -right-32 top-1/4 h-80 w-80 rounded-full bg-red-700/20 blur-[100px]"></div>

        <section class="relative mx-auto grid w-full max-w-6xl items-center gap-12 px-5 py-10 sm:px-8 lg:grid-cols-[1.1fr_0.9fr] lg:gap-20">
            <div class="hidden lg:block">
                <div class="mb-10 text-3xl font-black tracking-[0.12em]" aria-label="THAIFLIX">
                    <span class="text-white">THAI</span><span class="text-[#e50914]">FLIX</span>
                </div>

                <p class="mb-5 inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-4 py-2 text-xs font-semibold uppercase tracking-[0.2em] text-neutral-300">
                    <span class="h-2 w-2 rounded-full bg-[#e50914] shadow-[0_0_12px_#e50914]"></span>
                    Seu próximo filme está aqui
                </p>
                <h1 class="max-w-xl text-5xl font-bold leading-tight xl:text-6xl">
                    Histórias que ficam com você.
                </h1>
                <p class="mt-6 max-w-lg text-lg leading-relaxed text-neutral-300">
                    Entre na sua conta e continue explorando um catálogo feito para a sua próxima sessão.
                </p>
            </div>

            <article class="mx-auto w-full max-w-md rounded-3xl border border-white/10 bg-[#111115]/85 p-7 shadow-2xl shadow-black/50 backdrop-blur-xl sm:p-10">
                <div class="mb-8 text-center lg:hidden">
                    <div class="text-3xl font-black tracking-[0.12em]" aria-label="THAIFLIX">
                        <span class="text-white">THAI</span><span class="text-[#e50914]">FLIX</span>
                    </div>
                </div>

                <p class="mb-2 text-sm font-semibold uppercase tracking-[0.2em] text-[#ff555d]">A sua sessão começa agora</p>
                <h2 class="text-3xl font-bold tracking-tight">Bem-vindo de volta</h2>
                <p class="mt-2 text-sm text-neutral-400">Entre para descobrir o que assistir hoje.</p>

                <form class="mt-8 flex flex-col gap-5" @submit.prevent="entrar">
                    <div class="flex flex-col">
                        <label for="email" class="mb-2 text-sm font-medium text-neutral-300">Usuário</label>
                        <input id="email" v-model="username"
                            class="rounded-xl border border-white/10 bg-white/[0.06] px-4 py-3.5 text-white placeholder:text-neutral-500 transition focus:border-red-500 focus:bg-white/[0.09] focus:outline-none focus:ring-4 focus:ring-red-600/15"
                            type="text" placeholder="Digite seu usuário" autocomplete="username" />
                    </div>

                    <div class="flex flex-col">
                        <label for="senha" class="mb-2 text-sm font-medium text-neutral-300">Senha</label>
                        <input id="senha" v-model="senha"
                            class="rounded-xl border border-white/10 bg-white/[0.06] px-4 py-3.5 text-white placeholder:text-neutral-500 transition focus:border-red-500 focus:bg-white/[0.09] focus:outline-none focus:ring-4 focus:ring-red-600/15"
                            type="password" placeholder="Digite sua senha" autocomplete="current-password" />
                    </div>

                    <p v-if="erro" class="text-sm text-orange-400" role="alert">{{ erro }}</p>
                    <p v-if="sessionMessage" class="text-sm text-amber-300" role="status">
                        {{ sessionMessage }}
                    </p>

                    <button
                        class="mt-2 w-full rounded-xl bg-gradient-to-r from-[#e50914] to-[#b20710] px-5 py-3.5 font-bold text-white shadow-lg shadow-red-950/40 transition hover:brightness-110 focus:outline-none focus:ring-4 focus:ring-red-500/30"
                        type="submit">
                        Entrar
                    </button>
                </form>

                <p class="mt-7 text-center text-sm text-neutral-400">
                    Ainda não tem conta?
                    <router-link class="font-semibold text-red-400 transition hover:text-red-300" to="/cadastro">Criar uma conta</router-link>
                </p>
            </article>
        </section>
    </main>
</template>

<script setup>
import { computed, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import backgroundImage from '@/assets/images/fundo-login.png'

import api from '@/services/api'
import { saveAccessToken } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const username = ref('')
const senha = ref('')
const erro = ref('')
const sessionMessage = computed(() => {
    if (route.query.sessionExpired === '1') {
        return 'Sua sessão expirou. Faça login novamente para continuar.'
    }

    if (route.query.relogin === '1') {
        return 'Faça login novamente para renovar sua sessão.'
    }

    return ''
})

async function entrar() {

    if (!username.value || !senha.value) {
        erro.value = 'Preencha usuário e senha.'
        return
    }

    try {
        const resposta = await api.post('token/', {
            username: username.value,
            password: senha.value,
        })
        saveAccessToken(resposta.data.access, username.value)
        erro.value = ''
        const redirect = route.query.redirect
        const destino = typeof redirect === 'string' && redirect.startsWith('/') && !redirect.startsWith('//')
            ? redirect
            : '/'
        router.replace(destino)
    } catch (e) {
        erro.value = e.response?.status === 401
            ? 'Usuário ou senha incorretos.'
            : 'Não foi possível conectar à API. Verifique se o servidor está rodando.'
    }
}
</script>