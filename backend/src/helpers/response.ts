import { Response } from 'express';

export const ok = (res: Response, code: number, message: string, data: unknown = null) =>
  res.status(code).json({ success: true, message, data });

export const fail = (res: Response, code: number, message: string, errors: unknown = null) =>
  res.status(code).json({ success: false, message, errors });
