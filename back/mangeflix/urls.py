from django.contrib import admin
from django.urls import path, include
from django.http import HttpResponse
from rest_framework.routers import DefaultRouter
from filmes.views import GeneroViewSet, FilmeViewSet, FavoritoViewSet

def home(request):
    return HttpResponse("Somativa APW")

router = DefaultRouter()
router.register(r'generos', GeneroViewSet)
router.register(r'filmes', FilmeViewSet)
router.register(r'favoritos', FavoritoViewSet)

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include(router.urls)),
    path('', home),
]
