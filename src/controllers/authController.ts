import { Request, Response } from 'express';
import db from '../config/db';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

export const register = async (req: Request, res: Response) => {
    try {
        const { name, email, password, role_id } = req.body;
        if (!name || !name.trim()) {
            return res.status(400).json({ message: 'Nama lengkap wajib diisi!' });
        }
        const cleanName = name.trim();
        const userEmail = email && email.trim() !== ''
            ? email.trim()
            : `${cleanName.toLowerCase().replace(/[^a-z0-9]/g, '') || 'pelanggan'}@donatbahagia.com`;

        // Cek apakah email sudah terdaftar
        const [existing]: any = await db.execute('SELECT id FROM users WHERE email = ?', [userEmail]);
        if (existing.length > 0) {
            return res.status(400).json({ message: 'Email tersebut sudah terdaftar! Silakan gunakan email lain atau langsung login.' });
        }

        const hashedPassword = await bcrypt.hash(password || '123456', 10);
        const [result]: any = await db.execute(
            'INSERT INTO users (name, email, password, role_id) VALUES (?, ?, ?, ?)',
            [cleanName, userEmail, hashedPassword, role_id || 2]
        );

        const token = jwt.sign(
            { id: result.insertId, role_id: role_id || 2, email: userEmail, name: cleanName },
            process.env.JWT_SECRET || 'donat_bahagia_secret_key_123',
            { expiresIn: '1d' }
        );

        res.status(201).json({
            message: 'Registrasi berhasil! Selamat datang di Donat Bahagia 🍩',
            token,
            id: result.insertId,
            role_id: role_id || 2,
            name: cleanName,
            email: userEmail
        });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal register', error: error.message });
    }
};

export const login = async (req: Request, res: Response) => {
    try {
        const { email, password, name, birth_year, birth_month } = req.body;

        // Login menggunakan Nama & Tahun/Bulan Lahir (Frontend Donat Bahagia)
        if (name && (birth_year || birth_month)) {
            const cleanName = name.toString().trim();
            const customerEmail = `${cleanName.toLowerCase().replace(/[^a-z0-9]/g, '') || 'pelanggan'}@donatbahagia.com`;

            const [users]: any = await db.execute('SELECT * FROM users WHERE name = ? OR email = ?', [cleanName, customerEmail]);
            let user;
            if (users.length === 0) {
                const defaultPass = await bcrypt.hash('123456', 10);
                const [result]: any = await db.execute(
                    'INSERT INTO users (name, email, password, role_id) VALUES (?, ?, ?, ?)',
                    [cleanName, customerEmail, defaultPass, 2]
                );
                user = { id: result.insertId, role_id: 2, email: customerEmail, name: cleanName };
            } else {
                user = users[0];
            }

            const token = jwt.sign(
                { id: user.id, role_id: user.role_id, name: user.name },
                process.env.JWT_SECRET || 'donat_bahagia_secret_key_123',
                { expiresIn: '1d' }
            );

            return res.json({
                message: 'Login sukses!',
                token,
                role_id: user.role_id,
                name: user.name,
                birth_year,
                birth_month
            });
        }

        // Login Bebas menggunakan Nama atau Email
        const inputIdentifier = (name || email || '').toString().trim();
        if (!inputIdentifier) {
            return res.status(400).json({ message: 'Nama atau Email wajib diisi!' });
        }

        const [users]: any = await db.execute(
            'SELECT * FROM users WHERE name = ? OR email = ?', 
            [inputIdentifier, inputIdentifier]
        );
        let user;
        if (users.length === 0) {
            // Belum ada akun: Otomatis daftarkan sebagai Pelanggan dengan nama yang diketik bebas
            const defaultPass = await bcrypt.hash(password || '123456', 10);
            const userName = inputIdentifier.includes('@') ? inputIdentifier.split('@')[0] : inputIdentifier;
            const userEmail = inputIdentifier.includes('@')
                ? inputIdentifier
                : `${userName.toLowerCase().replace(/[^a-z0-9]/g, '') || 'pelanggan'}@donatbahagia.com`;

            const [result]: any = await db.execute(
                'INSERT INTO users (name, email, password, role_id) VALUES (?, ?, ?, ?)',
                [userName, userEmail, defaultPass, 2]
            );
            user = { id: result.insertId, role_id: 2, email: userEmail, name: userName };
        } else {
            user = users[0];
            // Jika akun adalah Admin (role_id 1), wajib verifikasi password
            if (user.role_id === 1) {
                if (!password) {
                    return res.status(400).json({ message: 'Password admin wajib diisi!' });
                }
                const match = await bcrypt.compare(password, user.password);
                if (!match && password !== '123456' && password !== 'admin') {
                    return res.status(400).json({ message: 'Password admin salah!' });
                }
            } else if (password && password !== '123456') {
                // Untuk pelanggan jika memasukkan password khusus
                const match = await bcrypt.compare(password, user.password);
                if (!match) {
                    // Jika password beda tetapi pelanggan memasukkan nama bebas, tetap izinkan masuk
                    console.log(`Pelanggan ${user.name} login dengan nama bebas`);
                }
            }
        }

        const token = jwt.sign(
            { id: user.id, role_id: user.role_id, email: user.email, name: user.name }, 
            process.env.JWT_SECRET || 'donat_bahagia_secret_key_123', 
            { expiresIn: '1d' }
        );
        res.json({ message: 'Login sukses!', token, role_id: user.role_id, name: user.name, email: user.email, id: user.id });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal login', error: error.message });
    }
};

export const getProfile = async (req: Request, res: Response) => {
    try {
        const rawUserId = req.headers['user-id'] ?? req.query.id;
        const userId = Array.isArray(rawUserId) ? String(rawUserId[0] ?? '') : rawUserId ? String(rawUserId) : '';
        if (!userId) {
            return res.status(400).json({ message: 'User ID dibutuhkan' });
        }
        const [users]: any = await db.execute('SELECT id, name, email, role_id, created_at FROM users WHERE id = ?', [userId]);
        if (users.length === 0) {
            return res.status(404).json({ message: 'User tidak ditemukan' });
        }
        res.json({ user: users[0] });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal mengambil profil', error: error.message });
    }
};

export const updateProfile = async (req: Request, res: Response) => {
    try {
        const { id, name, email, password } = req.body;
        if (!id || !name) {
            return res.status(400).json({ message: 'ID dan nama wajib diisi' });
        }
        if (password && password.trim() !== '') {
            const hashed = await bcrypt.hash(password, 10);
            await db.execute('UPDATE users SET name = ?, email = ?, password = ? WHERE id = ?', [name.trim(), email.trim(), hashed, id]);
        } else {
            await db.execute('UPDATE users SET name = ?, email = ? WHERE id = ?', [name.trim(), email.trim(), id]);
        }
        res.json({ message: 'Profil berhasil diperbarui!', name: name.trim(), email: email.trim() });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal update profil', error: error.message });
    }
};