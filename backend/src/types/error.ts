// Error yang boleh membawa status HTTP (dipakai upload-middleware & error-middleware)
export interface AppError extends Error {
  status?: number;
  code?: string;
  type?: string;
}
