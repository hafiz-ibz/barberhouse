import { Router } from 'express';
import { body, param } from 'express-validator';
import * as booking from '../controllers/booking-controller';
import { authenticate, authorize } from '../middleware/auth-middleware';
import upload from '../middleware/upload-middleware';
import validate from '../middleware/validate-middleware';

const router = Router();

const idRule = param('id').isInt({ min: 1 }).withMessage('ID tidak valid');
const today = (): string => new Date().toLocaleDateString('en-CA'); // YYYY-MM-DD

const bookingRules = (isUpdate = false) => {
  const w = <T extends { optional: () => T }>(chain: T): T => (isUpdate ? chain.optional() : chain);
  return [
    w(body('service_id')).isInt({ min: 1 }).withMessage('Layanan wajib dipilih'),
    w(body('booking_date'))
      .isDate({ format: 'YYYY-MM-DD', strictMode: true })
      .withMessage('Tanggal harus format YYYY-MM-DD')
      .custom((v: string) => v >= today())
      .withMessage('Tanggal tidak boleh di masa lalu'),
    w(body('booking_time'))
      .matches(/^([01]\d|2[0-3]):[0-5]\d$/)
      .withMessage('Jam harus format HH:MM')
      .custom((v: string) => v >= '09:00' && v <= '21:00')
      .withMessage('Jam operasional 09:00 - 21:00'),
    body('notes').optional().isLength({ max: 500 }).withMessage('Catatan maksimal 500 karakter'),
  ];
};

router.use(authenticate);

router.get('/', booking.getAll);
router.get('/:id', idRule, validate, booking.getById);
router.post('/', authorize('customer'), upload.single('image'), bookingRules(), validate, booking.create);
router.put(
  '/:id',
  authorize('customer'),
  upload.single('image'),
  idRule,
  bookingRules(true),
  validate,
  booking.update
);
router.patch(
  '/:id/status',
  authorize('admin'),
  idRule,
  body('status').isIn(['pending', 'confirmed', 'done', 'cancelled']).withMessage('Status tidak valid'),
  validate,
  booking.updateStatus
);
router.delete('/:id', idRule, validate, booking.remove);

export default router;
