// Menambahkan properti `user` ke objek Request Express (diisi oleh auth-middleware)
declare global {
  namespace Express {
    interface Request {
      user?: {
        id: number;
        role: 'admin' | 'customer';
      };
    }
  }
}

export {};
