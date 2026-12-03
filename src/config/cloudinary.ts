import { v2 as cloudinary } from 'cloudinary';
import dotenv from 'dotenv';
import fs from 'fs';

dotenv.config();

cloudinary.config({
    cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
    api_key: process.env.CLOUDINARY_API_KEY,
    api_secret: process.env.CLOUDINARY_API_SECRET,
    secure: true
});

/**
 * Upload file lokal ke Cloudinary dan hapus file temporer lokal setelah berhasil.
 */
export const uploadToCloudinary = async (filePath: string, folder = 'donat_bahagia/products'): Promise<string> => {
    try {
        const result = await cloudinary.uploader.upload(filePath, {
            folder,
            resource_type: 'image',
        });
        
        // Bersihkan file sementara
        if (fs.existsSync(filePath)) {
            try {
                fs.unlinkSync(filePath);
            } catch (unlinkErr) {
                console.warn('Gagal menghapus file temporer lokal:', unlinkErr);
            }
        }

        return result.secure_url;
    } catch (error) {
        // Tetap coba hapus file temporer jika upload gagal
        if (fs.existsSync(filePath)) {
            try { fs.unlinkSync(filePath); } catch (_) {}
        }
        throw error;
    }
};

export default cloudinary;
