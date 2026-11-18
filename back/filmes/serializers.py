from rest_framework import serializers
from .models import Genero, Filme, Favorito

class GeneroSerializer(serializers.ModelSerializer):
    class Meta:
        model = Genero
        fields = "__all__"

class FilmeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Filme
        fields = "__all__"

class FavoritoSerializer(serializers.ModelSerializer):
    class Meta:
        model = Favorito
        fields = "__all__"