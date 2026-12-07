import { NextFunction, Request, Response } from 'express';
import { ResultSetHeader } from 'mysql2';
import pool from '../config/db';
import { fail, ok } from '../helpers/response';
import { Service, ServiceBody } from '../types/service';

// GET /api/services  (publik - untuk halaman home)
export const getAll = async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const [rows] = await pool.query<Service[]>('SELECT * FROM services ORDER BY price ASC');
    return ok(res, 200, 'Daftar layanan', rows);
  } catch (e) {
    next(e);
  }
};

// GET /api/services/:id
export const getById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const [rows] = await pool.query<Service[]>('SELECT * FROM services WHERE id = ?', [req.params.id]);
    if (!rows.length) return fail(res, 404, 'Layanan tidak ditemukan');
    return ok(res, 200, 'Detail layanan', rows[0]);
  } catch (e) {
    next(e);
  }
};

// POST /api/services  (admin)
export const create = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { name, description, includes, price, duration_minutes } = req.body as ServiceBody;
    const [r] = await pool.query<ResultSetHeader>(
      'INSERT INTO services (name, description, includes, price, duration_minutes) VALUES (?,?,?,?,?)',
      [name, description || null, includes || null, price, duration_minutes || 30]
    );
    const [rows] = await pool.query<Service[]>('SELECT * FROM services WHERE id = ?', [r.insertId]);
    return ok(res, 201, 'Layanan berhasil ditambahkan', rows[0]);
  } catch (e) {
    next(e);
  }
};

// PUT /api/services/:id  (admin)
export const update = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { name, description, includes, price, duration_minutes } = req.body as ServiceBody;
    const [r] = await pool.query<ResultSetHeader>(
      'UPDATE services SET name=?, description=?, includes=?, price=?, duration_minutes=? WHERE id=?',
      [name, description || null, includes || null, price, duration_minutes || 30, req.params.id]
    );
    if (!r.affectedRows) return fail(res, 404, 'Layanan tidak ditemukan');
    const [rows] = await pool.query<Service[]>('SELECT * FROM services WHERE id = ?', [req.params.id]);
    return ok(res, 200, 'Layanan berhasil diperbarui', rows[0]);
  } catch (e) {
    next(e);
  }
};

// DELETE /api/services/:id  (admin)
export const remove = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const [r] = await pool.query<ResultSetHeader>('DELETE FROM services WHERE id = ?', [req.params.id]);
    if (!r.affectedRows) return fail(res, 404, 'Layanan tidak ditemukan');
    return ok(res, 200, 'Layanan berhasil dihapus');
  } catch (e) {
    if ((e as { code?: string }).code === 'ER_ROW_IS_REFERENCED_2')
      return fail(res, 409, 'Layanan tidak dapat dihapus karena sudah dipakai pada booking');
    next(e);
  }
};
