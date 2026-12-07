import { RowDataPacket } from 'mysql2';

export type BookingStatus = 'pending' | 'confirmed' | 'done' | 'cancelled';

// Baris tabel `bookings`
export interface Booking extends RowDataPacket {
  id: number;
  user_id: number;
  service_id: number;
  booking_date: string;
  booking_time: string;
  notes: string | null;
  image_url: string | null;
  image_public_id: string | null;
  status: BookingStatus;
  created_at: string;
}

// Hasil JOIN bookings + services + users
export interface BookingDetail extends Booking {
  service_name: string;
  service_price: number;
  service_includes: string | null;
  customer_name: string;
  customer_phone: string | null;
}

export interface BookingBody {
  service_id?: number | string;
  booking_date?: string;
  booking_time?: string;
  notes?: string;
  remove_image?: string;
}
