const express = require('express');
const pool = require('../db/pool');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// Todas las rutas de tareas requieren un token valido
router.use(authMiddleware);

// GET /api/tasks - lista todas las tareas del usuario autenticado
router.get('/', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, title, description, completed, created_at, updated_at FROM tasks WHERE user_id = $1 ORDER BY created_at DESC',
      [req.user.id]
    );
    return res.json({ tasks: result.rows });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error al obtener las tareas' });
  }
});

// GET /api/tasks/:id - obtiene una tarea especifica
router.get('/:id', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, title, description, completed, created_at, updated_at FROM tasks WHERE id = $1 AND user_id = $2',
      [req.params.id, req.user.id]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Tarea no encontrada' });
    }
    return res.json({ task: result.rows[0] });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error al obtener la tarea' });
  }
});

// POST /api/tasks - crea una nueva tarea
router.post('/', async (req, res) => {
  const { title, description } = req.body;
  if (!title) {
    return res.status(400).json({ error: 'El titulo es requerido' });
  }
  try {
    const result = await pool.query(
      'INSERT INTO tasks (user_id, title, description) VALUES ($1, $2, $3) RETURNING id, title, description, completed, created_at, updated_at',
      [req.user.id, title, description || null]
    );
    return res.status(201).json({ task: result.rows[0] });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error al crear la tarea' });
  }
});

// PUT /api/tasks/:id - actualiza una tarea existente
router.put('/:id', async (req, res) => {
  const { title, description, completed } = req.body;
  try {
    const existing = await pool.query(
      'SELECT id FROM tasks WHERE id = $1 AND user_id = $2',
      [req.params.id, req.user.id]
    );
    if (existing.rows.length === 0) {
      return res.status(404).json({ error: 'Tarea no encontrada' });
    }

    const result = await pool.query(
      `UPDATE tasks SET
        title = COALESCE($1, title),
        description = COALESCE($2, description),
        completed = COALESCE($3, completed),
        updated_at = NOW()
       WHERE id = $4 AND user_id = $5
       RETURNING id, title, description, completed, created_at, updated_at`,
      [title, description, completed, req.params.id, req.user.id]
    );
    return res.json({ task: result.rows[0] });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error al actualizar la tarea' });
  }
});

// DELETE /api/tasks/:id - borra una tarea
router.delete('/:id', async (req, res) => {
  try {
    const result = await pool.query(
      'DELETE FROM tasks WHERE id = $1 AND user_id = $2 RETURNING id',
      [req.params.id, req.user.id]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Tarea no encontrada' });
    }
    return res.json({ message: 'Tarea eliminada correctamente' });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error al eliminar la tarea' });
  }
});

module.exports = router;
