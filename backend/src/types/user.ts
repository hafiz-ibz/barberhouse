import { RowDataPacket } from 'mysql2';

export type UserRole = 'admin' | 'customer';

// Baris tabel `users`
export interface User extends RowDataPacket {
  id: number;
  name: string;
  email: string;
  password: string;
  phone: string | null;
  role: UserRole;
  created_at: string;
}

// Data user yang aman dikirim ke client (tanpa password)
export interface PublicUser {
  id: number;
  name: string;
  email: string;
  phone: string | null;
  role: UserRole;
}

export interface RegisterBody {
  name: string;
  email: string;
  password: string;
  phone?: string;
}

export interface LoginBody {
  email: string;
  password: string;
}
