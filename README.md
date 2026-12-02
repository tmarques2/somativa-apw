# THAIFLIX

THAIFLIX é uma aplicação full-stack para explorar um catálogo de filmes, disponível como site Vue e aplicativo Flutter. O backend Django fornece a API, autenticação e dados compartilhados.

Este repositório contém o frontend em `front/` e o aplicativo em `mobile/`. O backend e a cópia do frontend publicada na Netlify são repositórios separados:

- Backend: https://github.com/tmarques2/backend-somativa-apw
- Frontend publicado: https://github.com/tmarques2/frontend-somativa-apw

## Objetivo

Oferecer uma experiência simples para descobrir filmes, consultar informações e sinopses, filtrar por gênero e guardar títulos para assistir depois.

## Funcionalidades

- Cadastro e login com autenticação JWT.
- Catálogo com busca, filtro por gênero, carrossel e página de detalhes.
- Favoritos persistidos por conta no banco de dados e sincronizados com a API.
- Interface adaptável a celular, tablet e desktop.
- Catálogo inicial de 12 filmes com pôster, gênero, ano, duração e avaliação, carregado por um comando idempotente.
- Aplicativo Flutter com cadastro, login, sessão segura e catálogo com estados de carregamento e erro.

## Tecnologias

- **Frontend:** Vue 3, Vite, Vue Router, Pinia e Tailwind CSS.
- **Backend:** Django, Django REST Framework e Simple JWT.
- **Banco de dados:** SQLite local e PostgreSQL na Railway.
- **Testes:** Vitest e Playwright no frontend; testes de API Django e Flutter no aplicativo.

## Estrutura do projeto

```text
somativa-apw/
front/
  src/
    components/       componentes Vue reutilizáveis
    data/             dados de destaque da página inicial
    services/          comunicação com a API
    stores/            autenticação e favoritos
    utils/             utilitários, incluindo resolução dos pôsteres
    views/             páginas da aplicação
    e2e/               teste de ponta a ponta dos fluxos principais
    package.json
mobile/
    lib/                telas Flutter, serviços HTTP e sessão segura
    test/               testes do aplicativo e dos serviços
    assets/images/      logotipos, fundos e pôsteres do catálogo
backend-somativa-apw/   repositório Django separado
frontend-somativa-apw/  repositório Vue publicado na Netlify
filminis/              projeto de referência separado; não é necessário para executar o THAIFLIX
```

Para executar o backend localmente a partir de um clone deste repositório, clone o repositório Django na mesma pasta:

```powershell
git clone https://github.com/tmarques2/backend-somativa-apw.git
```

## Requisitos

- Python 3.12 ou 3.13.
- Node.js `^22.18.0` ou `>=24.12.0`.
- npm.

## Como executar localmente

Abra dois terminais: um para o backend e outro para o frontend.

### 1. Preparar e iniciar o backend

No primeiro uso, crie e ative o ambiente virtual, instale as dependências, aplique as migrações e carregue o catálogo:

```powershell
cd backend-somativa-apw
py -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
$env:SECRET_KEY = (& python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())")
$env:DEBUG = "True"
$env:ALLOWED_HOSTS = "localhost,127.0.0.1"
$env:CORS_ALLOWED_ORIGINS = "http://localhost:5173,http://127.0.0.1:5173"
python manage.py migrate
python manage.py seed_catalog
python manage.py runserver
```

O backend ficará disponível em `http://localhost:8000`. O comando `seed_catalog` pode ser executado novamente: ele atualiza os filmes existentes sem duplicá-los. O backend carrega as variáveis do ambiente ou de `backend-somativa-apw/.env`. Na Railway, configure uma `SECRET_KEY` persistente, `DEBUG=False`, `ALLOWED_HOSTS=.up.railway.app` e um banco PostgreSQL conectado para fornecer `DATABASE_URL`. O CORS inclui o frontend local; quando publicar na Netlify, adicione a URL exata do site à variável Railway `CORS_ALLOWED_ORIGINS`, preservando também `http://localhost:5173`.

Se o ambiente virtual já estiver criado, pule `py -m venv venv`. Para comandos futuros, ative-o novamente com `.\venv\Scripts\Activate.ps1`.

### 2. Instalar e iniciar o frontend

Em outro terminal, na raiz do repositório:

```powershell
cd front
npm ci
npm run dev
```

Abra `http://localhost:5173`. A URL padrão da API é `https://backend-somativa-apw-production.up.railway.app/api/`. Para usar um backend local, configure `$env:VITE_API_BASE_URL = "http://localhost:8000/api/"` antes de iniciar o Vite.

Crie uma conta pela tela de cadastro para entrar. O token de acesso dura 60 minutos; o site avisa quando faltam cerca de 5 minutos para expirar. Os favoritos ficam associados à conta autenticada e sincronizados no banco de dados.

### 3. Executar o aplicativo Flutter

Instale o Flutter SDK e execute os comandos na pasta `mobile`:

```powershell
cd mobile
flutter pub get
flutter run -d chrome
```

O app usa a API Railway por padrão. Para desenvolvimento com backend local, passe a URL local:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/
```

Em dispositivo físico, troque `10.0.2.2` pelo IP do computador e inclua esse IP em `ALLOWED_HOSTS`. O token é guardado com `flutter_secure_storage`. O app oferece início, catálogo com busca e filtro por gênero, detalhes do filme e favoritos sincronizados com a conta; o catálogo pode ser atualizado pelo botão ou gesto de atualização.

## API

As rotas da API estão sob `/api/`:

| Método/rota | Descrição |
| --- | --- |
| `POST /api/usuarios/cadastro/` | Cadastrar usuário (rota atual) |
| `POST /api/usuarios/cadastrar/` | Rota de cadastro mantida para compatibilidade |
| `POST /api/token/` | Obter tokens de acesso e atualização |
| `POST /api/token/refresh/` | Atualizar token de acesso |
| `GET /api/filmes/` | Listar os filmes |
| `GET /api/filmes/{id}/` | Consultar um filme |
| `GET /api/generos/` | Listar os gêneros |
| `GET /api/favoritos/` | Listar somente os favoritos da conta autenticada |
| `GET /api/favoritos/{id}/` | Consultar favorito pertencente à conta autenticada |
| `POST /api/favoritos/` | Favoritar filme com `{ "filme": <id> }` |
| `DELETE /api/favoritos/{id}/` | Remover favorito pertencente à conta autenticada |

Cadastro, login e consultas de filmes são públicos. Operações de favoritos exigem JWT; o servidor aplica o usuário do token, impede duplicatas por conta e oculta registros de outros usuários.

## Testes e build

### Backend

Na pasta `backend-somativa-apw`, execute:

```powershell
python manage.py test filmes
```

Os testes usam um banco temporário e não alteram o `db.sqlite3` de desenvolvimento.

### Frontend web

Em `front`, execute os testes unitários, build e o teste de ponta a ponta:

```powershell
npm test
npm run build
npx playwright install chromium
npm run test:e2e
```

O teste E2E cobre cadastro, login, catálogo e inclusão de favorito, simulando as respostas da API.

Para executar os testes unitários conforme os arquivos mudam:

```powershell
npm run test:watch
```

### Aplicativo Flutter

Em `mobile`, execute:

```powershell
flutter analyze
flutter test
```

Os workflows do GitHub Actions executam os testes Django no repositório do backend e os testes Vitest, build Vue, E2E Playwright e análise/testes Flutter neste repositório, em push e pull request.

## Observações de implantação

O projeto lê os dados sensíveis de variáveis de ambiente. Antes de publicar, configure `SECRET_KEY`, `DEBUG=False`, `ALLOWED_HOSTS`, `CORS_ALLOWED_ORIGINS`, HTTPS e as demais opções de implantação. O SQLite local é adequado para desenvolvimento; a Railway deve usar um banco gerenciado e backups.
