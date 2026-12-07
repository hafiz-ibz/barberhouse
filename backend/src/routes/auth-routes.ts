import { Router } from 'express';
import { body } from 'express-validator';
import * as auth from '../controllers/auth-controller';
import { authenticate } from '../middleware/auth-middleware';
import validate from '../middleware/validate-middleware';

const router = Router();

router.post(
  '/register',
  [
    body('name').trim().notEmpty().withMessage('Nama wajib diisi'),
    body('email').isEmail().withMessage('Email tidak valid').normalizeEmail(),
    body('password').isLength({ min: 6 }).withMessage('Password minimal 6 karakter'),
    body('phone').optional({ checkFalsy: true }).matches(/^[0-9+]{8,15}$/).withMessage('Nomor HP tidak valid'),
  ],
  validate,
  auth.register
);

router.post(
  '/login',
  [
    body('email').isEmail().withMessage('Email tidak valid').normalizeEmail(),
    body('password').notEmpty().withMessage('Password wajib diisi'),
  ],
  validate,
  auth.login
);

router.get('/me', authenticate, auth.me);

export default router;
