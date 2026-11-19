import axios from 'axios';
import { getAccessToken } from '@/stores/auth'

const api = axios.create({
    baseURL: 'http://localhost:8000/api/'
});

api.interceptors.request.use((config) => {
    const token = getAccessToken()
    if (token) {
        config.headers.set('Authorization', `Bearer ${token}`)
    }
    return config
})

export default api;