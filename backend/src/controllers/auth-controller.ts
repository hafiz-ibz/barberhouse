import { NextFunction, Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { ResultSetHeader } from 'mysql2';
import pool from '../config/db';
import { fail, ok } from '../helpers/response';
import { LoginBody, PublicUser, RegisterBody, User } from '../types/user';

const sign = (u: Pick<PublicUser, 'id' | 'role'>): string =>
  jwt.sign({ id: u.id, role: u.role }, process.env.JWT_SECRET as string, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  } as jwt.SignOptions);

const publicUser = (u: User): PublicUser => ({
  id: u.id,
  name: u.name,
  email: u.email,
  phone: u.phone,
  role: u.role,
});

// POST /api/auth/register  (role selalu 'customer')
export const register = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { name, email, password, phone } = req.body as RegisterBody;
    const [exist] = await pool.query<User[]>('SELECT id FROM users WHERE email = ?', [email]);
    if (exist.length) return fail(res, 409, 'Email sudah terdaftar');

    const hash = await bcrypt.hash(password, 10);
    const [r] = await pool.query<ResultSetHeader>(
      'INSERT INTO users (name, email, password, phone, role) VALUES (?,?,?,?,?)',
      [name, email, hash, phone || null, 'customer']
    );
    const user: PublicUser = { id: r.insertId, name, email, phone: phone || null, role: 'customer' };
    return ok(res, 201, 'Registrasi berhasil', { token: sign(user), user });
  } catch (e) {
    next(e);
  }
};

// POST /api/auth/login
export const login = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { email, password } = req.body as LoginBody;
    const [rows] = await pool.query<User[]>('SELECT * FROM users WHERE email = ?', [email]);
    if (!rows.length || !(await bcrypt.compare(password, rows[0].password)))
      return fail(res, 401, 'Email atau password salah');
    return ok(res, 200, 'Login berhasil', { token: sign(rows[0]), user: publicUser(rows[0]) });
  } catch (e) {
    next(e);
  }
};

// GET /api/auth/me
export const me = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const [rows] = await pool.query<User[]>('SELECT * FROM users WHERE id = ?', [req.user!.id]);
    if (!rows.length) return fail(res, 401, 'Akun tidak ditemukan');
    return ok(res, 200, 'Data pengguna', publicUser(rows[0]));
  } catch (e) {
    next(e);
  }
};
