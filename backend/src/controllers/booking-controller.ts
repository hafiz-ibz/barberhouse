
import { NextFunction, Request, Response } from 'express';
import { UploadApiResponse } from 'cloudinary';
import { ResultSetHeader } from 'mysql2';
import pool from '../config/db';
import { destroyImage, uploadBuffer } from '../config/cloudinary';
import { fail, ok } from '../helpers/response';
import { Booking, BookingBody, BookingDetail } from '../types/booking';
import { Service } from '../types/service';

const BASE = `
  SELECT b.*, s.name AS service_name, s.price AS service_price, s.includes AS service_includes,
         u.name AS customer_name, u.phone AS customer_phone
  FROM bookings b
  JOIN services s ON s.id = b.service_id
  JOIN users u ON u.id = b.user_id`;

const findOne = async (id: number | string): Promise<BookingDetail | undefined> => {
  const [rows] = await pool.query<BookingDetail[]>(`${BASE} WHERE b.id = ?`, [id]);
  return rows[0];
};

const slotTaken = async (date: string, time: string, excludeId = 0): Promise<boolean> => {
  const [rows] = await pool.query<Booking[]>(
    "SELECT id FROM bookings WHERE booking_date=? AND booking_time=? AND status<>'cancelled' AND id<>?",
    [date, time, excludeId]
  );
  return rows.length > 0;
};

// GET /api/bookings -> customer: milik sendiri | admin: semua
export const getAll = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const isAdmin = req.user!.role === 'admin';

    console.log('=== CEK BOOKING ===');
    console.log('User ID:', req.user!.id);
    console.log('Role:', req.user!.role);

    const [rows] = await pool.query<BookingDetail[]>(
      `${BASE} ${isAdmin ? '' : 'WHERE b.user_id = ?'} ORDER BY b.booking_date DESC, b.booking_time DESC`,
      isAdmin ? [] : [req.user!.id]
    );

    console.log('Jumlah booking ditemukan:', rows.length);

    return ok(res, 200, 'Daftar booking', rows);
  } catch (e) {
    next(e);
  }
};

// GET /api/bookings/:id
export const getById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const b = await findOne(req.params.id);
    if (!b || (req.user!.role !== 'admin' && b.user_id !== req.user!.id))
      return fail(res, 404, 'Booking tidak ditemukan');
    return ok(res, 200, 'Detail booking', b);
  } catch (e) {
    next(e);
  }
};

// POST /api/bookings (customer)
export const create = async (req: Request, res: Response, next: NextFunction) => {
  let uploaded: UploadApiResponse | null = null;
  try {
    const { service_id, booking_date, booking_time, notes } = req.body as BookingBody;

    const [svc] = await pool.query<Service[]>('SELECT id FROM services WHERE id = ?', [service_id]);
    if (!svc.length) return fail(res, 404, 'Layanan tidak ditemukan');

    if (await slotTaken(booking_date!, booking_time!))
      return fail(res, 409, 'Jadwal tersebut sudah dibooking, pilih jam lain');

    if (req.file) uploaded = await uploadBuffer(req.file.buffer);

    const [r] = await pool.query<ResultSetHeader>(
      `INSERT INTO bookings (user_id, service_id, booking_date, booking_time, notes, image_url, image_public_id)
       VALUES (?,?,?,?,?,?,?)`,
      [
        req.user!.id,
        service_id,
        booking_date,
        booking_time,
        notes || null,
        uploaded?.secure_url || null,
        uploaded?.public_id || null,
      ]
    );

    return ok(res, 201, 'Booking berhasil dibuat', await findOne(r.insertId));
  } catch (e) {
    if (uploaded) await destroyImage(uploaded.public_id);
    next(e);
  }
};

// PUT /api/bookings/:id (customer pemilik, status pending)
export const update = async (req: Request, res: Response, next: NextFunction) => {
  let uploaded: UploadApiResponse | null = null;
  try {
    const body = req.body as BookingBody;

    const [rows] = await pool.query<Booking[]>(
      'SELECT * FROM bookings WHERE id=? AND user_id=?',
      [req.params.id, req.user!.id]
    );

    if (!rows.length) return fail(res, 404, 'Booking tidak ditemukan');

    const old = rows[0];
    if (old.status !== 'pending')
      return fail(res, 409, 'Booking yang sudah diproses tidak dapat diubah');

    const service_id = body.service_id ?? old.service_id;
    const booking_date = body.booking_date ?? old.booking_date;
    const booking_time = body.booking_time ?? old.booking_time.slice(0, 5);
    const notes = body.notes ?? old.notes;

    const [svc] = await pool.query<Service[]>(
      'SELECT id FROM services WHERE id = ?',
      [service_id]
    );

    if (!svc.length) return fail(res, 404, 'Layanan tidak ditemukan');

    if (await slotTaken(booking_date, booking_time, old.id))
      return fail(res, 409, 'Jadwal tersebut sudah dibooking, pilih jam lain');

    let image_url = old.image_url;
    let image_public_id = old.image_public_id;

    if (req.file) {
      uploaded = await uploadBuffer(req.file.buffer);
      image_url = uploaded.secure_url;
      image_public_id = uploaded.public_id;
    } else if (body.remove_image === 'true') {
      image_url = null;
      image_public_id = null;
    }

    await pool.query(
      `UPDATE bookings SET service_id=?, booking_date=?, booking_time=?, notes=?, image_url=?, image_public_id=? WHERE id=?`,
      [service_id, booking_date, booking_time, notes, image_url, image_public_id, old.id]
    );

    if (image_public_id !== old.image_public_id)
      await destroyImage(old.image_public_id);

    return ok(res, 200, 'Booking berhasil diperbarui', await findOne(old.id));
  } catch (e) {
    if (uploaded) await destroyImage(uploaded.public_id);
    next(e);
  }
};

// PATCH /api/bookings/:id/status (admin)
export const updateStatus = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const [r] = await pool.query<ResultSetHeader>(
      'UPDATE bookings SET status=? WHERE id=?',
      [req.body.status, req.params.id]
    );

    if (!r.affectedRows) return fail(res, 404, 'Booking tidak ditemukan');

    return ok(res, 200, 'Status booking diperbarui', await findOne(req.params.id));
  } catch (e) {
    next(e);
  }
};

// DELETE /api/bookings/:id (customer pemilik / admin)
export const remove = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const [rows] = await pool.query<Booking[]>(
      'SELECT * FROM bookings WHERE id = ?',
      [req.params.id]
    );

    if (!rows.length || (req.user!.role !== 'admin' && rows[0].user_id !== req.user!.id))
      return fail(res, 404, 'Booking tidak ditemukan');

    await pool.query('DELETE FROM bookings WHERE id = ?', [req.params.id]);
    await destroyImage(rows[0].image_public_id);

    return ok(res, 200, 'Booking berhasil dihapus');
  } catch (e) {
    next(e);
  }
};
