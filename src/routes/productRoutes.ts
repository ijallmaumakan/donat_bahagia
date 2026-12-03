import { Router } from 'express';
import multer from 'multer';
import path from 'path';
import fs from 'fs';
import { getCategories, getProducts, createProduct, updateProduct, deleteProduct } from '../controllers/productController';
import { verifyToken, verifyAdmin } from '../middleware/authMiddleware';

const router = Router();

// Konfigurasi Multer Upload Gambar Donat
const uploadDest = process.env.VERCEL ? '/tmp/uploads' : './uploads/';
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        if (!fs.existsSync(uploadDest)) {
            fs.mkdirSync(uploadDest, { recursive: true });
        }
        cb(null, uploadDest);
    },
    filename: (req, file, cb) => cb(null, Date.now() + path.extname(file.originalname))
});
const upload = multer({ storage });

router.get('/categories', getCategories);
router.get('/products', getProducts);
router.post('/products', verifyToken as any, verifyAdmin as any, upload.single('image'), createProduct);
router.put('/products/:id', verifyToken as any, verifyAdmin as any, upload.single('image'), updateProduct);
router.delete('/products/:id', verifyToken as any, verifyAdmin as any, deleteProduct);

export default router;