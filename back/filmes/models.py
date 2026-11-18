from django.db import models

# Create your models here.
class Genero(models.Model):
    nome = models.CharField(max_length=255)

    def __str__(self):
        return self.nome

class Filme(models.Model):
    titulo = models.CharField(max_length=255)
    sinopse = models.TextField()
    genero = models.ForeignKey(Genero, on_delete=models.CASCADE)
    ano_lancamento = models.IntegerField()
    imagem = models.CharField(max_length=255)

    def __str__(self):
        return self.titulo