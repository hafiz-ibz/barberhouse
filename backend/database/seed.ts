// Jalankan: npm run seed  -> membuat akun uji + data layanan
import 'dotenv/config';
import bcrypt from 'bcryptjs';
import { RowDataPacket } from 'mysql2';
import pool from '../src/config/db';

(async () => {
  const users: [string, string, string, string][] = [
    ['Admin BarberHouse', 'admin@barberhouse.com', 'admin123', 'admin'],
    ['Pelanggan Demo', 'user@barberhouse.com', 'user123', 'customer'],
  ];
  for (const [name, email, pass, role] of users) {
    const [e] = await pool.query<RowDataPacket[]>('SELECT id FROM users WHERE email=?', [email]);
    if (!e.length)
      await pool.query('INSERT INTO users (name,email,password,role) VALUES (?,?,?,?)', [
        name,
        email,
        await bcrypt.hash(pass, 10),
        role,
      ]);
  }

  const [s] = await pool.query<RowDataPacket[]>('SELECT COUNT(*) c FROM services');
  if (s[0].c === 0) {
    await pool.query('INSERT INTO services (name, description, includes, price, duration_minutes) VALUES ?', [
      [
        ['Potongan Reguler', 'Cukur rambut standar, simpel dan rapi', 'Cukur', 25000, 30],
        ['Potongan A', 'Cukur + keramas + produk styling', 'Cukur,Keramas,Produk', 50000, 45],
        [
          'Potongan VIP',
          'Pengalaman premium dengan ruang tunggu eksklusif',
          'Ruang tunggu + snack,Cukur,Keramas,Produk,Pijat',
          100000,
          75,
        ],
      ],
    ]);
  }
  console.log('Seed selesai. Admin: admin@barberhouse.com / admin123 | User: user@barberhouse.com / user123');
  process.exit(0);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
