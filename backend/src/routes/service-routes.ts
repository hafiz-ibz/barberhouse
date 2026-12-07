import { Router } from 'express';
import { body, param } from 'express-validator';
import * as service from '../controllers/service-controller';
import { authenticate, authorize } from '../middleware/auth-middleware';
import validate from '../middleware/validate-middleware';

const router = Router();

const rules = [
  body('name').trim().notEmpty().withMessage('Nama layanan wajib diisi'),
  body('price').isInt({ min: 0 }).withMessage('Harga harus angka >= 0'),
  body('duration_minutes').optional().isInt({ min: 5, max: 480 }).withMessage('Durasi 5-480 menit'),
  body('description').optional().isLength({ max: 255 }).withMessage('Deskripsi maks 255 karakter'),
  body('includes').optional().isString(),
];
const idRule = param('id').isInt({ min: 1 }).withMessage('ID tidak valid');

// Publik
router.get('/', service.getAll);
router.get('/:id', idRule, validate, service.getById);

// Admin
router.post('/', authenticate, authorize('admin'), rules, validate, service.create);
router.put('/:id', authenticate, authorize('admin'), idRule, rules, validate, service.update);
router.delete('/:id', authenticate, authorize('admin'), idRule, validate, service.remove);

export default router;
