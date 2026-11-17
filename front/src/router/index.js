// Importa as funções que criam o roteador e o histórico de navegação do browser.
import { createRouter, createWebHistory } from 'vue-router';
import {useAuthStore} from "@/stores/auth";

// Cada objeto representa uma URL e o componente que será renderizado nela.
// meta.title é usado pela Navbar para mostrar o título da página atual.
const routes = [
  {
    path: '/',
    name: 'Home',
    component: () => import('@/views/HomeView.vue'),
    meta: { title: 'Home' }
  },
  {
    path: '/about',
    name: 'About',
    component: () => import('@/views/AboutView.vue'),
    meta: { title: 'About' }
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/LoginView.vue'),
    meta: { title: 'Login' }
  },
  {
    path: '/catalogo',
    name: 'catalogo',
    component: () => import('@/views/CatalogoView.vue'),
    meta: { title: 'Catalogo' }
  },
  {
    path: '/admin',
    name: 'admin',
    component: () => import('@/views/AdminDashboardView.vue'),
    meta: { title: 'admin' }
  },
  {
    path: '/detalhes',
    name: 'detalhes',
    component: () => import('@/views/MovieDetailsView.vue'),
    meta: { title: 'detalhes' }
  }
]

const router = createRouter ({
    history: createWebHistory(),
    routes,
});

// O router é importado pelo main.js e registrado na aplicação.
export default router;