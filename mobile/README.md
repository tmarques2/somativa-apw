# THAIFLIX Mobile

Aplicativo Flutter em desenvolvimento, iniciado pela tela de login integrada à API Django.

## Executar no Flutter Web

Com o backend Django rodando em `http://localhost:8000`, execute o app no navegador:

```powershell
flutter run -d chrome
```

No navegador, o app usa `http://localhost:8000/api/` por padrão. O backend permite conexões CORS de `localhost` e `127.0.0.1` em portas de desenvolvimento locais.

## Executar no emulador Android

Inicie o backend na pasta `back`:

```powershell
python manage.py runserver
```

No emulador Android, o app usa `http://10.0.2.2:8000/api/` por padrão para acessar o Django executado no computador. Em um dispositivo físico, inicie o backend aceitando conexões da rede:

```powershell
python manage.py runserver 0.0.0.0:8000
```

Depois informe o endereço IPv4 do computador na mesma rede:

```powershell
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/
```

Troque `192.168.1.10` pelo endereço real do computador. O dispositivo e o computador precisam estar na mesma rede, e o firewall deve permitir a conexão.

O app envia usuário e senha para `POST /api/token/` e guarda o token de acesso no armazenamento seguro do dispositivo. O uso de HTTP sem criptografia está habilitado apenas para desenvolvimento local; use HTTPS em uma implantação real.

## Validar

```powershell
flutter analyze
flutter test
```
