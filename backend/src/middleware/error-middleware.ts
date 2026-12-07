import { ErrorRequestHandler } from 'express';
import { AppError } from '../types/error';

const errorHandler: ErrorRequestHandler = (err: AppError, _req, res, _next) => {
  let status = err.status || 500;
  let message = err.message || 'Terjadi kesalahan pada server';

  if (err.code === 'LIMIT_FILE_SIZE') {
    status = 413;
    message = 'Ukuran gambar maksimal 3 MB';
  } else if (err.type === 'entity.parse.failed') {
    status = 400;
    message = 'Format JSON tidak valid';
  } else if (status === 500) {
    console.error(err);
  }

  res.status(status).json({
    success: false,
    message: status === 500 ? 'Terjadi kesalahan pada server' : message,
    errors: null,
  });
};

export default errorHandler;
