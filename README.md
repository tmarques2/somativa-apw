# THAIFLIX

THAIFLIX é uma aplicação web para explorar um catálogo de filmes. O projeto foi desenvolvido como aplicação full-stack: o frontend apresenta os filmes e o backend fornece a API, autenticação e dados do catálogo.

## Objetivo

Oferecer uma experiência simples para descobrir filmes, consultar informações e sinopses, filtrar por gênero e guardar títulos para assistir depois.

## Funcionalidades

- Cadastro e login com autenticação JWT.
- Catálogo com busca, filtro por gênero, carrossel e página de detalhes.
- Lista de favoritos, com dados salvos no navegador.
- Interface adaptável a celular, tablet e desktop.
- Catálogo inicial de 12 filmes, carregado por um comando idempotente.

## Tecnologias

- **Frontend:** Vue 3, Vite, Vue Router, Pinia e Tailwind CSS.
- **Backend:** Django, Django REST Framework e Simple JWT.
- **Banco de dados:** SQLite.
- **Testes:** Vitest no frontend e test runner nativo do Django no backend.

## Estrutura do projeto

```text
back/
  filmes/             modelos, API, testes e comando de carga do catálogo
  mangeflix/          configurações e rotas do Django
  manage.py
  requirements.txt
  db.sqlite3
front/
  src/
    components/       componentes Vue reutilizáveis
    data/             dados de destaque da página inicial
    services/          comunicação com a API
    stores/            autenticação e favoritos
    utils/             utilitários, incluindo resolução dos pôsteres
    views/             páginas da aplicação
  package.json
filminis/              projeto de referência separado; não é necessário para executar o THAIFLIX
```

## Requisitos

- Python 3.12 ou superior.
- Node.js `^22.18.0` ou `>=24.12.0`.
- npm.

## Como executar localmente

Abra dois terminais: um para o backend e outro para o frontend.

### 1. Preparar e iniciar o backend

No primeiro uso, crie e ative o ambiente virtual, instale as dependências, aplique as migrações e carregue o catálogo:

```powershell
cd back
py -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py seed_catalog
python manage.py runserver
```

O backend ficará disponível em `http://localhost:8000`. O comando `seed_catalog` pode ser executado novamente: ele atualiza os filmes existentes sem duplicá-los.

Se o ambiente virtual já estiver criado, pule `py -m venv venv`. Para comandos futuros, ative-o novamente com `.\venv\Scripts\Activate.ps1`.

### 2. Instalar e iniciar o frontend

Em outro terminal, na raiz do repositório:

```powershell
cd front
npm install
npm run dev
```

Abra `http://localhost:5173`. A URL da API usada pelo frontend está configurada em `front/src/services/api.js` e, no ambiente local, aponta para `http://localhost:8000/api/`.

Crie uma conta pela tela de cadastro para entrar. O token de acesso dura 60 minutos; o site avisa quando faltam cerca de 5 minutos para expirar. Os favoritos são mantidos no armazenamento local do navegador e não são sincronizados entre dispositivos.

## API

As rotas da API estão sob `/api/`:

| Método/rota | Descrição |
| --- | --- |
| `POST /api/usuarios/cadastrar/` | Cadastrar usuário |
| `POST /api/token/` | Obter tokens de acesso e atualização |
| `POST /api/token/refresh/` | Atualizar token de acesso |
| `/api/filmes/` | Consultar e administrar filmes |
| `/api/generos/` | Consultar e administrar gêneros |
| `/api/favoritos/` | Consultar e administrar registros de favoritos da API |

As operações da API, exceto cadastro e obtenção/atualização de tokens, exigem autenticação JWT.

## Testes e build

### Backend

Na pasta `back`, execute:

```powershell
python manage.py test filmes
```

Os testes usam um banco temporário e não alteram o `db.sqlite3` de desenvolvimento.

### Frontend

Na pasta `front`, execute todos os testes uma vez:

```powershell
npm test
```

Para executar novamente os testes conforme os arquivos mudam:

```powershell
npm run test:watch
```

Para gerar a versão de produção:

```powershell
npm run build
```

## Observações de segurança

As configurações atuais do Django são voltadas ao desenvolvimento local. Antes de publicar o projeto, configure uma `SECRET_KEY` segura fora do código, desative `DEBUG` e ajuste `ALLOWED_HOSTS`, CORS e as configurações de implantação.
