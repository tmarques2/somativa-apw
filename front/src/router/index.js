// Importa as funções que criam o roteador e o histórico de navegação do browser.
import { createRouter, createWebHistory } from 'vue-router';
import { isAuthenticated } from '@/stores/auth'

// Cada objeto representa uma URL e o componente que será renderizado nela.
const routes = [
  {
    path: '/',
    component: () => import('@/components/MainLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      {
        path: '',
        name: 'Home',
        component: () => import('@/views/HomeView.vue'),
      },
      {
        path: 'about',
        name: 'About',
        component: () => import('@/views/AboutView.vue'),
      },
      {
        path: 'catalogo',
        name: 'catalogo',
        component: () => import('@/views/CatalogoView.vue'),
      },
      {
        path: 'favoritos',
        name: 'favoritos',
        component: () => import('@/views/FavoriteView.vue'),
      },
      {
        path: 'detalhes',
        name: 'detalhes',
        component: () => import('@/views/MovieDetailsView.vue'),
      },
    ],
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/LoginView.vue'),
  },
  {
    path: '/cadastro',
    name: 'Cadastro',
    component: () => import('@/views/CadastroView.vue'),
  },
]

const router = createRouter ({
    history: createWebHistory(),
    routes,
});

router.beforeEach((to) => {
  const authenticated = isAuthenticated()

  if (to.meta.requiresAuth && !authenticated) {
    return { name: 'Login', query: { redirect: to.fullPath } }
  }

  if (to.name === 'Login' && authenticated) {
    return { name: 'Home' }
  }
})

// O router é importado pelo main.js e registrado na aplicação.
export default router;