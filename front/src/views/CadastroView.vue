<template>
    <main class="relative isolate flex min-h-screen items-center overflow-hidden bg-[#08080b] text-white">
        <img :src="backgroundImage" alt="" aria-hidden="true"
            class="absolute inset-0 h-full w-full object-cover opacity-60" />
        <div class="absolute inset-0 bg-gradient-to-l from-[#08080b] via-[#08080b]/80 to-[#08080b]/55"></div>
        <div class="absolute inset-0 bg-gradient-to-t from-[#08080b]/50 via-transparent to-[#08080b]/20"></div>
        <div class="absolute -left-32 top-1/4 h-80 w-80 rounded-full bg-red-700/20 blur-[100px]"></div>

        <section class="relative mx-auto grid w-full max-w-6xl grid-cols-1 items-center gap-0 px-4 py-2 sm:gap-8 sm:px-8 sm:py-3 lg:grid-cols-[0.9fr_1.1fr] lg:gap-20 lg:py-4">
            <article class="mx-auto w-full max-w-md rounded-3xl border border-white/10 bg-[#111115]/85 p-4 shadow-2xl shadow-black/50 backdrop-blur-xl sm:p-5 lg:p-6">
                <p class="mb-2 text-sm font-semibold uppercase tracking-[0.2em] text-[#ff555d]">Sua próxima sessão começa aqui</p>
                <h1 class="text-3xl font-bold tracking-tight">Crie sua conta</h1>
                <p class="mt-1.5 text-sm text-neutral-400 sm:mt-2">Cadastre-se para explorar nosso catálogo.</p>

                <form class="mt-4 flex flex-col gap-2 sm:mt-5 sm:gap-3" @submit.prevent="cadastrar">
                    <div class="flex flex-col">
                        <label for="username" class="mb-1 text-sm font-medium text-neutral-300 sm:mb-1.5">Usuário</label>
                        <input id="username" v-model="username"
                            class="rounded-xl border border-white/10 bg-white/[0.06] px-4 py-2.5 text-white placeholder:text-neutral-500 transition focus:border-red-500 focus:bg-white/[0.09] focus:outline-none focus:ring-4 focus:ring-red-600/15 sm:py-3"
                            type="text" placeholder="Digite seu usuário" autocomplete="username" required />
                    </div>

                    <div class="flex flex-col">
                        <label for="email" class="mb-1 text-sm font-medium text-neutral-300 sm:mb-1.5">Email</label>
                        <input id="email" v-model="email"
                            class="rounded-xl border border-white/10 bg-white/[0.06] px-4 py-2.5 text-white placeholder:text-neutral-500 transition focus:border-red-500 focus:bg-white/[0.09] focus:outline-none focus:ring-4 focus:ring-red-600/15 sm:py-3"
                            type="email" placeholder="Digite seu email" autocomplete="email" required />
                    </div>

                    <div class="flex flex-col">
                        <label for="password" class="mb-1 text-sm font-medium text-neutral-300 sm:mb-1.5">Senha</label>
                        <input id="password" v-model="password"
                            class="rounded-xl border border-white/10 bg-white/[0.06] px-4 py-2.5 text-white placeholder:text-neutral-500 transition focus:border-red-500 focus:bg-white/[0.09] focus:outline-none focus:ring-4 focus:ring-red-600/15 sm:py-3"
                            type="password" placeholder="Digite sua senha" autocomplete="new-password" required />
                    </div>

                    <p v-if="erro" class="text-sm text-orange-400" role="alert">{{ erro }}</p>

                    <button
                        class="mt-1 w-full rounded-xl bg-gradient-to-r from-[#e50914] to-[#b20710] px-5 py-2.5 font-bold text-white shadow-lg shadow-red-950/40 transition hover:brightness-110 focus:outline-none focus:ring-4 focus:ring-red-500/30 sm:mt-1 sm:py-3"
                        type="submit">
                        Criar conta
                    </button>
                </form>

                <p class="mt-4 text-center text-sm text-neutral-400 sm:mt-5">
                    Já possui conta?
                    <router-link class="font-semibold text-red-400 transition hover:text-red-300" to="/login">Fazer login</router-link>
                </p>
            </article>

            <div class="hidden lg:block">
                <div class="mb-10 text-3xl font-black tracking-[0.12em]" aria-label="THAIFLIX">
                    <span class="text-white">THAI</span><span class="text-[#e50914]">FLIX</span>
                </div>

                <p class="mb-5 inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-4 py-2 text-xs font-semibold uppercase tracking-[0.2em] text-neutral-300">
                    <span class="h-2 w-2 rounded-full bg-[#e50914] shadow-[0_0_12px_#e50914]"></span>
                    Seu próximo filme está aqui
                </p>
                <h2 class="max-w-xl text-5xl font-bold leading-tight xl:text-6xl">
                    Histórias que ficam com você.
                </h2>
                <p class="mt-6 max-w-lg text-lg leading-relaxed text-neutral-300">
                    Crie sua conta e descubra um catálogo feito para a sua próxima sessão.
                </p>
            </div>
        </section>
    </main>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import backgroundImage from '@/assets/images/fundo-login.png'
import api from '@/services/api'

const router = useRouter()
const username = ref('')
const email = ref('')
const password = ref('')
const erro = ref('')

async function cadastrar() {
    erro.value = ''

    try {
        await api.post('usuarios/cadastro/', {
            username: username.value,
            email: email.value,
            password: password.value,
        })

        router.push({ name: 'Login' })
    } catch (e) {
        const dados = e.response?.data
        erro.value =
            dados?.username?.[0] ||
            dados?.email?.[0] ||
            dados?.password?.[0] ||
            'Não foi possível criar conta'
    }
}
</script>
