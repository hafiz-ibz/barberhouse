import { NextFunction, Request, Response } from 'express';
import { validationResult } from 'express-validator';
import { fail } from '../helpers/response';

const validate = (req: Request, res: Response, next: NextFunction) => {
  const result = validationResult(req);
  if (result.isEmpty()) return next();
  const errors = result.array().map((e) => ({
    field: e.type === 'field' ? e.path : e.type,
    message: e.msg as string,
  }));
  return fail(res, 422, errors[0].message, errors);
};

export default validate;
