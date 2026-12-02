# THAIFLIX Mobile

Aplicativo Flutter integrado à API Django, com a identidade escura e vermelha do site, cadastro, autenticação JWT, início, catálogo, detalhes e favoritos sincronizados por usuário.

## Executar no Flutter Web

Execute o app no navegador; por padrão ele usa a API Railway:

```powershell
flutter run -d chrome
```

Para apontar ao backend local, use `--dart-define=API_BASE_URL=http://localhost:8000/api/`. O backend local permite conexões CORS de `localhost` e `127.0.0.1` em portas de desenvolvimento.

## Executar no emulador Android

O emulador também usa a API Railway por padrão. Para desenvolver com backend local, inicie-o na pasta `backend-somativa-apw`:

```powershell
$env:ALLOWED_HOSTS = "localhost,127.0.0.1,10.0.2.2,192.168.1.10"
python manage.py runserver 0.0.0.0:8000
```

```powershell
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/
```

Para um dispositivo físico, inicie o backend em `0.0.0.0:8000`, inclua o IP do computador em `ALLOWED_HOSTS` e passe esse IP em `API_BASE_URL`. O dispositivo e o computador precisam estar na mesma rede, e o firewall deve permitir a conexão.

Para usar a API da Railway, não passe `--dart-define`: `https://backend-somativa-apw-production.up.railway.app/api/` é o padrão. O token de acesso é guardado no armazenamento seguro do dispositivo.

O app envia o cadastro para `POST /api/usuarios/cadastro/`, faz login por `POST /api/token/` e guarda o token no armazenamento seguro. Depois do login, a navegação oferece:

- **Início:** carrossel automático de banners dos filmes, com navegação por gesto, setas e indicadores.
- **Catálogo:** busca por título, filtro por gênero, pôsteres e avaliação.
- **Detalhes:** sinopse, gêneros, ano, duração e avaliação do filme.
- **Favoritos:** lista persistida na conta, com inclusão e remoção pela API.

O catálogo e os gêneros são carregados de `GET /api/filmes/` e `GET /api/generos/`. Os favoritos usam `GET /api/favoritos/`, `POST /api/favoritos/` e `DELETE /api/favoritos/{id}/`, sempre com o token da conta autenticada. As telas apresentam estados de carregamento, lista vazia e erro; o catálogo também pode ser atualizado por gesto ou botão. Sessões expiradas retornam à tela de login. O uso de HTTP sem criptografia é apenas para desenvolvimento local; em implantação, use HTTPS.

## Validar

```powershell
flutter analyze
flutter test
```
