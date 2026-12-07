import multer from 'multer';
import { AppError } from '../types/error';

const ALLOWED = ['image/jpeg', 'image/png', 'image/webp'];

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 3 * 1024 * 1024 }, // 3 MB
  fileFilter: (_req, file, cb) => {
    if (!ALLOWED.includes(file.mimetype)) {
      const err: AppError = new Error('Format gambar harus JPG, PNG, atau WEBP');
      err.status = 400;
      return cb(err);
    }
    cb(null, true);
  },
});

export default upload;
