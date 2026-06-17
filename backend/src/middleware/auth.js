const jwt = require('jsonwebtoken');

/**
 * Verifica el token JWT enviado en el header Authorization: Bearer <token>
 * Este token funciona como la "sesion segura" del usuario:
 *  - Tiene una expiracion corta (ver JWT_EXPIRES_IN en .env)
 *  - Va firmado con una clave secreta del servidor (no se puede falsificar)
 *  - No almacena datos sensibles, solo el id y username del usuario
 */
function authMiddleware(req, res, next) {
  const header = req.headers.authorization;

  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Token no proporcionado' });
  }

  const token = header.split(' ')[1];

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    req.user = { id: payload.id, username: payload.username };
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Token invalido o expirado' });
  }
}

module.exports = authMiddleware;
