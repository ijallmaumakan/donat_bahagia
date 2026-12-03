import express, { Express, Request, Response } from 'express';
import cors from 'cors';
import path from 'path';
import fs from 'fs';
import dotenv from 'dotenv';

import authRoutes from './routes/authRoutes';
import productRoutes from './routes/productRoutes';

dotenv.config();

const app: Express = express();

app.use(express.json());
app.use(cors());

const uploadDir = process.env.VERCEL ? '/tmp/uploads' : path.join(__dirname, '../uploads');
if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
}
app.use('/uploads', express.static(uploadDir));

app.use('/api/auth', authRoutes);
app.use('/api', authRoutes);
app.use('/api', productRoutes);

app.get('/api/image-proxy', async (req: Request, res: Response) => {
    const imageUrl = req.query.url as string;
    if (!imageUrl) return res.status(400).send('URL gambar diperlukan');
    try {
        const response = await fetch(imageUrl, {
            headers: {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
            }
        });
        if (!response.ok) {
            return res.status(response.status).send('Gagal mengambil gambar');
        }
        const buffer = await response.arrayBuffer();
        const contentType = response.headers.get('content-type') || 'image/jpeg';
        res.setHeader('Content-Type', contentType);
        res.setHeader('Access-Control-Allow-Origin', '*');
        res.setHeader('Cache-Control', 'public, max-age=86400');
        res.send(Buffer.from(buffer));
    } catch (e: any) {
        res.status(500).send('Error loading image');
    }
});

app.get('/', (req: Request, res: Response) => {
    res.json({ message: 'API Backend Donat Bahagia Aktif!' });
});

const PORT = process.env.PORT || 3000;
if (!process.env.VERCEL) {
    app.listen(PORT, () => {
        console.log(`Server Backend TypeScript Donat Bahagia aktif di port ${PORT}`);
    });
}

export default app;