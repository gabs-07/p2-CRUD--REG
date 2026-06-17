# Práctica 2 — App móvil CRUD con servicio REST (Flutter + Node/Express + PostgreSQL)

Proyecto para la unidad de aprendizaje **Desarrollo de aplicaciones móviles nativas** (ESCOM-IPN).
Implementa un backend REST dockerizado con autenticación JWT (contraseñas cifradas con bcrypt)
y una app móvil en **Flutter** que consume ese backend para hacer CRUD de **Tareas**.

## Estructura del repositorio

```
practica2/
├── backend/                # API REST (Node.js + Express + PostgreSQL)
│   ├── src/
│   │   ├── db/pool.js
│   │   ├── middleware/auth.js
│   │   ├── routes/auth.js
│   │   ├── routes/tasks.js
│   │   └── index.js
│   ├── Dockerfile
│   ├── init.sql
│   ├── package.json
│   ├── .env               # variables de entorno usadas por docker-compose
│   └── .env.example
├── docker-compose.yml      # orquesta backend + base de datos
└── mobile_app/             # App Flutter
    ├── lib/
    │   ├── main.dart
    │   ├── models/task.dart
    │   ├── services/auth_service.dart
    │   ├── services/task_service.dart
    │   ├── screens/{home,login,register,tasks}_screen.dart
    │   └── widgets/{app_drawer,task_form_dialog}.dart
    └── pubspec.yaml
```

## 1. Levantar el backend con Docker

Requisitos: Docker y Docker Compose instalados.

```bash
cd practica2
docker compose up --build
```

Esto levanta dos contenedores:
- **db**: PostgreSQL 16, con el esquema de `init.sql` (tablas `users` y `tasks`) ya creado.
- **backend**: API Express escuchando en `http://localhost:3000`.

Prueba rápida de que el servicio está arriba:

```bash
curl http://localhost:3000/api/health
# {"status":"ok"}
```

### Endpoints disponibles

| Método | Ruta                  | Protegido | Descripción                          |
|--------|-----------------------|-----------|---------------------------------------|
| POST   | /api/auth/register     | No        | Registra un usuario (password hasheado)|
| POST   | /api/auth/login        | No        | Login, devuelve un JWT                |
| GET    | /api/tasks             | Sí (JWT)  | Lista las tareas del usuario          |
| GET    | /api/tasks/:id         | Sí (JWT)  | Obtiene una tarea                     |
| POST   | /api/tasks             | Sí (JWT)  | Crea una tarea                        |
| PUT    | /api/tasks/:id         | Sí (JWT)  | Actualiza una tarea                   |
| DELETE | /api/tasks/:id         | Sí (JWT)  | Elimina una tarea                     |

Las rutas de tareas requieren el header `Authorization: Bearer <token>` obtenido en el login.

## 2. Preparar la app Flutter

Requisitos: Flutter SDK instalado (`flutter doctor` sin errores), Android Studio / emulador configurado.

Como este repositorio ya incluye `lib/` y `pubspec.yaml`, solo falta generar las carpetas nativas
(`android/`, `ios/`, etc.) que Flutter crea automáticamente:

```bash
cd mobile_app
flutter create . --platforms=android
flutter pub get
```

> `flutter create .` **no sobrescribe** los archivos que ya existen en `lib/` ni `pubspec.yaml`;
> solo genera la carpeta `android/` (y el resto del andamiaje nativo) que falta.

### Habilitar tráfico HTTP en Android (solo para desarrollo)

El backend de esta práctica corre en `http://` (sin HTTPS) para simplificar las pruebas locales.
Android bloquea el tráfico HTTP por defecto desde la API 28, así que hay que habilitarlo
explícitamente **solo en modo desarrollo**. Ver el archivo `mobile_app/ANDROID_SETUP.md` con el
paso a paso (agregar `android:usesCleartextTraffic="true"` y permiso de Internet).

### Configurar la URL del backend

En `lib/services/auth_service.dart` está la constante `ApiConfig.baseUrl`:

- Emulador de Android → `http://10.0.2.2:3000/api` (ya configurado por defecto).
- Dispositivo físico en la misma red Wi-Fi → cambia `10.0.2.2` por la IP local de tu computadora
  (por ejemplo `http://192.168.1.50:3000/api`).

### Ejecutar la app

```bash
flutter run
```

## 3. Flujo de uso

1. Se abre la pantalla principal con un menú (Drawer) que permite ir a **Inicio de Sesión** o
   **Registro de Usuario**.
2. El usuario se registra (la contraseña se cifra con bcrypt antes de guardarse en la BD).
3. El usuario inicia sesión y recibe un JWT, que la app guarda cifrado con `flutter_secure_storage`.
4. Con sesión activa, el menú muestra **Operaciones CRUD**, que lleva a la pantalla de Tareas:
   crear, listar, editar, marcar como completada y eliminar tareas (todo contra el backend REST).
5. Al cerrar sesión, el token se borra del almacenamiento seguro del dispositivo.

## Decisiones de seguridad

- **Contraseñas**: se cifran dos veces. Primero la app las cifra con SHA-256 en el dispositivo
  **antes** de enviarlas por la red (la contraseña en texto plano nunca sale del teléfono), y luego
  el backend vuelve a cifrar ese valor con `bcrypt` (10 rondas de salt) antes de guardarlo en la
  base de datos. Así ni la red ni la base de datos llegan a ver la contraseña original.
- **Sesiones**: se usa JWT firmado con clave secreta del servidor y expiración corta (2 horas por
  defecto). Es el mecanismo recomendado para clientes móviles (a diferencia de cookies de sesión,
  que son más naturales en navegadores web).
- **Almacenamiento del token en el dispositivo**: `flutter_secure_storage`, que usa Keystore en
  Android y Keychain en iOS, evitando que el token quede expuesto en texto plano.
- **Rate limiting** en `/api/auth/*` para mitigar ataques de fuerza bruta.
- **Helmet + CORS** en el backend para cabeceras HTTP seguras.
- **Autorización por usuario**: todas las consultas de tareas filtran por `user_id`, así un usuario
  no puede ver ni modificar tareas de otro.

## Pendiente antes de entregar

- Subir este repositorio a GitHub (público).
- Cambiar `JWT_SECRET` en `backend/.env` por un valor propio antes de cualquier despliegue real.
- Tomar capturas de pantalla de la app funcionando y agregarlas al informe (`informe.md`).
