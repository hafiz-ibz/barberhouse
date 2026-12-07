import { NextFunction, Request, RequestHandler, Response } from 'express';
import jwt from 'jsonwebtoken';
import { fail } from '../helpers/response';
import { UserRole } from '../types/user';

interface TokenPayload {
  id: number;
  role: UserRole;
}

// Autentikasi: cek token JWT
export const authenticate = (req: Request, res: Response, next: NextFunction) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return fail(res, 401, 'Token tidak ditemukan, silakan login');
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET as string) as TokenPayload;
    req.user = { id: payload.id, role: payload.role };
    next();
  } catch {
    return fail(res, 401, 'Token tidak valid atau kedaluwarsa');
  }
};

// Otorisasi: batasi berdasarkan role
export const authorize =
  (...roles: UserRole[]): RequestHandler =>
  (req, res, next) =>
    req.user && roles.includes(req.user.role)
      ? next()
      : fail(res, 403, 'Anda tidak memiliki hak akses untuk aksi ini');
