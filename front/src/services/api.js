import axios from 'axios';
import { getAccessToken } from '@/stores/auth'

const api = axios.create({
    baseURL: import.meta.env.VITE_API_BASE_URL
        || 'https://backend-somativa-apw-production.up.railway.app/api/'
});

api.interceptors.request.use((config) => {
    const token = getAccessToken()
    if (token) {
        config.headers.set('Authorization', `Bearer ${token}`)
    }
    return config
})

export default api;