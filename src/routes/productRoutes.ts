import { Router } from 'express';
import multer from 'multer';
import path from 'path';
import { getCategories, getProducts, createProduct, updateProduct, deleteProduct } from '../controllers/productController';
import { verifyToken, verifyAdmin } from '../middleware/authMiddleware';

const router = Router();

// Konfigurasi Multer Upload Gambar Donat
const storage = multer.diskStorage({
    destination: (req, file, cb) => cb(null, './uploads/'),
    filename: (req, file, cb) => cb(null, Date.now() + path.extname(file.originalname))
});
const upload = multer({ storage });

router.get('/categories', getCategories);
router.get('/products', getProducts);
router.post('/products', verifyToken as any, verifyAdmin as any, upload.single('image'), createProduct);
router.put('/products/:id', verifyToken as any, verifyAdmin as any, upload.single('image'), updateProduct);
router.delete('/products/:id', verifyToken as any, verifyAdmin as any, deleteProduct);

export default router;