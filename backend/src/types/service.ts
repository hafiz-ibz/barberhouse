import { RowDataPacket } from 'mysql2';

// Baris tabel `services`
export interface Service extends RowDataPacket {
  id: number;
  name: string;
  description: string | null;
  includes: string | null;
  price: number;
  duration_minutes: number;
  created_at: string;
}

export interface ServiceBody {
  name: string;
  description?: string;
  includes?: string;
  price: number;
  duration_minutes?: number;
}
