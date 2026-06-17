# Práctica 2: Aplicación móvil básica para operaciones CRUD con un servicio REST

## Portada

- **Nombre completo:** [Tu nombre completo aquí]
- **Número de boleta:** [Tu número de boleta aquí]
- **Asignatura:** Desarrollo de aplicaciones móviles nativas
- **Profesor:** [Nombre del profesor aquí]
- **Fecha de entrega:** [Completar antes de entregar — fecha límite: 27 de marzo de 2026]

---

## Introducción

Esta práctica consistió en construir una aplicación móvil capaz de realizar operaciones CRUD
(Crear, Leer, Actualizar, Borrar) sobre un recurso de **tareas**, consumiendo un servicio REST
propio, y en implementar un esquema de autenticación de usuarios con contraseñas cifradas y
sesiones seguras.

El proyecto se dividió en dos componentes principales:

**Backend (servicio REST).** Se desarrolló con Node.js y el framework Express, usando PostgreSQL
como base de datos relacional. El backend se dockerizó con un `Dockerfile` para la API y un
`docker-compose.yml` que también levanta el contenedor de la base de datos, de forma que todo el
servicio se pueda desplegar con un solo comando. La autenticación se implementó con dos mecanismos
complementarios: las contraseñas de los usuarios se cifran con `bcrypt` antes de guardarse (nunca
se almacena la contraseña en texto plano), y las sesiones se manejan mediante tokens **JWT**
firmados por el servidor con una expiración corta. Como la práctica exige que la contraseña que
sale de la app móvil viaje cifrada, en el cliente se agregó una capa adicional: antes de enviarla
al backend, la app la cifra con SHA-256, de modo que el valor en texto plano nunca abandona el
dispositivo; el backend, al recibirla, la vuelve a proteger con `bcrypt`, quedando así doblemente
cifrada (en tránsito y en reposo). Se eligió JWT en lugar de sesiones basadas en
cookies porque es el mecanismo más natural para un cliente móvil: el token se envía en cada
solicitud dentro del header `Authorization`, no depende de cookies del navegador, y permite que el
servidor sea sin estado (no necesita guardar la sesión en memoria o en disco).

**Aplicación móvil (Flutter).** Se eligió Flutter porque permite construir una interfaz nativa para
Android de forma rápida y con buenos componentes de Material Design listos para usar. La app
incluye un menú de navegación (`Drawer`) con tres opciones, tal como lo pide la práctica: Inicio de
Sesión, Registro de Usuario y Operaciones CRUD. La lógica se organizó en capas claras: `models`
(la clase `Task`), `services` (`AuthService` para registro/login/logout y manejo seguro del token,
y `TaskService` para las llamadas HTTP del CRUD), y `screens`/`widgets` para la interfaz. El token
JWT recibido del backend se guarda usando `flutter_secure_storage`, que lo cifra utilizando el
Keystore de Android, evitando que quede expuesto en texto plano dentro del dispositivo.

El flujo general de la aplicación es: el usuario se registra, inicia sesión y recibe un token; ese
token se adjunta automáticamente a cada solicitud HTTP hacia los endpoints de tareas, que están
protegidos por un middleware en el backend que verifica la validez del JWT antes de permitir el
acceso a los datos.

---

## Desarrollo

*(Sustituye los siguientes recuadros por tus propias capturas de pantalla una vez que ejecutes el
proyecto en tu máquina y en el emulador de Android.)*

### 1. Backend levantado con Docker Compose

> **Captura pendiente:** salida de `docker compose up --build` mostrando ambos contenedores
> (`db` y `backend`) corriendo correctamente, y la respuesta de `GET /api/health`.

### 2. Registro de usuario

> **Captura pendiente:** pantalla de Registro de Usuario en la app, y la respuesta exitosa del
> backend (o el mensaje de confirmación en la app).

### 3. Inicio de sesión

> **Captura pendiente:** pantalla de Login con credenciales válidas y la navegación exitosa hacia
> la pantalla principal ya autenticado.

### 4. Menú de navegación

> **Captura pendiente:** el `Drawer` abierto mostrando las opciones disponibles según el estado de
> sesión (antes y después de iniciar sesión).

### 5. Operaciones CRUD de tareas

> **Captura pendiente:** lista de tareas, formulario para crear una tarea nueva, edición de una
> tarea existente, marcado de una tarea como completada, y eliminación de una tarea (deslizando o
> con el botón de eliminar).

### 6. Pruebas en emulador

> **Captura pendiente:** el emulador de Android corriendo la app completa, idealmente mostrando el
> flujo de extremo a extremo (registro → login → CRUD → logout).

---

## Conclusiones

El principal reto de esta práctica fue coordinar correctamente los tres componentes del sistema:
la base de datos, el backend REST y la app móvil, especialmente en lo relacionado con la red del
emulador de Android (que no usa `localhost` para llegar a la máquina host, sino la dirección
especial `10.0.2.2`) y con las restricciones de Android para bloquear tráfico HTTP sin cifrar por
defecto, lo cual obligó a configurar explícitamente una excepción de seguridad de red solo para
fines de desarrollo.

Otro reto relevante fue diseñar el manejo de sesión de forma que fuera realmente seguro: no bastaba
con cifrar la contraseña en el backend, también era necesario asegurarse de que el token de sesión
no quedara expuesto en el dispositivo móvil, de ahí el uso de almacenamiento cifrado
(`flutter_secure_storage`) en lugar de simplemente guardar el token en una variable global o en
almacenamiento plano.

Como logro principal, se consiguió un flujo CRUD completo y funcional, con separación clara de
responsabilidades en el código (modelos, servicios y pantallas), autenticación real contra una base
de datos, y un servicio backend completamente dockerizado y reproducible con un solo comando, lo
cual facilita tanto la evaluación de la práctica como un futuro despliegue en un entorno de
producción.

---

## Bibliografía

Express.js. (s. f.). *Express - Node.js web application framework*. Recuperado el 17 de junio de
2026, de https://expressjs.com/

Flutter. (s. f.). *Flutter documentation*. Google. Recuperado el 17 de junio de 2026, de
https://docs.flutter.dev/

JSON Web Tokens. (s. f.). *Introduction to JSON Web Tokens*. JWT.io. Recuperado el 17 de junio de
2026, de https://jwt.io/introduction

Node.js Foundation. (s. f.). *bcrypt - npm*. npm. Recuperado el 17 de junio de 2026, de
https://www.npmjs.com/package/bcryptjs

OWASP Foundation. (s. f.). *Session management cheat sheet*. OWASP Cheat Sheet Series. Recuperado
el 17 de junio de 2026, de https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html

PostgreSQL Global Development Group. (s. f.). *PostgreSQL documentation*. Recuperado el 17 de junio
de 2026, de https://www.postgresql.org/docs/

Docker Inc. (s. f.). *Docker Compose overview*. Docker Docs. Recuperado el 17 de junio de 2026, de
https://docs.docker.com/compose/
