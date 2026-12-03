import { Request, Response } from 'express';
import db from '../config/db';
import { uploadToCloudinary } from '../config/cloudinary';

export const getCategories = async (req: Request, res: Response) => {
    try {
        const [rows] = await db.execute('SELECT * FROM categories');
        res.json(rows);
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal ambil kategori', error: error.message });
    }
};

export const getProducts = async (req: Request, res: Response) => {
    try {
        const [rows]: any = await db.execute(`
            SELECT products.*, categories.name AS category_name 
            FROM products 
            JOIN categories ON products.category_id = categories.id
            ORDER BY products.id ASC
        `);

        const host = `${req.protocol}://${req.get('host')}`;

        const formatted = rows.map((product: any) => {
            let img = product.image ? product.image.trim() : null;
            if (img) {
                if (img.startsWith('http://') || img.startsWith('https://')) {
                    if (img.includes('cloudinary.com')) {
                        // URL Cloudinary langsung dipakai secara optimal (sudah CDN & CORS aman)
                        img = img;
                    } else if (!img.includes('/api/image-proxy')) {
                        img = `${host}/api/image-proxy?url=${encodeURIComponent(img)}`;
                    }
                } else if (!img.startsWith('/')) {
                    img = `${host}/${img}`;
                } else {
                    img = `${host}${img}`;
                }
            }
            return {
                ...product,
                image: img
            };
        });

        res.json(formatted);
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal ambil data produk', error: error.message });
    }
};

export const createProduct = async (req: Request, res: Response) => {
    try {
        const { category_id, name, description, price, stock, image_url } = req.body;
        let image: string | null = null;

        // 1. Jika ada file gambar yang diunggah, kirim langsung ke Cloudinary
        if (req.file) {
            try {
                console.log(`Mengunggah foto ${req.file.originalname} ke Cloudinary...`);
                image = await uploadToCloudinary(req.file.path, 'donat_bahagia/products');
                console.log(`Berhasil upload ke Cloudinary: ${image}`);
            } catch (cloudErr: any) {
                console.error('Gagal upload ke Cloudinary, fallback ke penyimpanan lokal:', cloudErr.message);
                image = `uploads/${req.file.filename}`;
            }
        } else if (image_url && typeof image_url === 'string' && image_url.trim().length > 0) {
            image = image_url.trim();
        }

        const [result]: any = await db.execute(
            'INSERT INTO products (category_id, name, description, price, stock, image) VALUES (?, ?, ?, ?, ?, ?)',
            [category_id, name, description, price, stock, image]
        );

        res.status(201).json({ 
            message: 'Produk donat berhasil ditambahkan ke katalog!',
            product_id: result.insertId,
            image_url: image
        });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal tambah produk', error: error.message });
    }
};

export const updateProduct = async (req: Request, res: Response) => {
    try {
        const { id } = req.params;
        const { category_id, name, description, price, stock, image_url } = req.body;
        
        let query = 'UPDATE products SET category_id = ?, name = ?, description = ?, price = ?, stock = ?';
        let params: any[] = [category_id, name, description, price, stock];

        if (req.file) {
            try {
                console.log(`Mengunggah update foto ke Cloudinary...`);
                const cloudUrl = await uploadToCloudinary(req.file.path, 'donat_bahagia/products');
                query += ', image = ?';
                params.push(cloudUrl);
            } catch (cloudErr: any) {
                console.error('Gagal upload ke Cloudinary saat update, fallback lokal:', cloudErr.message);
                query += ', image = ?';
                params.push(`uploads/${req.file.filename}`);
            }
        } else if (image_url && typeof image_url === 'string' && image_url.trim().length > 0) {
            query += ', image = ?';
            params.push(image_url.trim());
        }
        
        query += ' WHERE id = ?';
        params.push(id);

        await db.execute(query, params);
        res.json({ message: 'Produk donat berhasil diperbarui!' });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal update produk', error: error.message });
    }
};

export const deleteProduct = async (req: Request, res: Response) => {
    try {
        const { id } = req.params;
        await db.execute('DELETE FROM products WHERE id = ?', [id]);
        res.json({ message: 'Produk donat berhasil dihapus!' });
    } catch (error: any) {
        res.status(500).json({ message: 'Gagal hapus produk', error: error.message });
    }
};
