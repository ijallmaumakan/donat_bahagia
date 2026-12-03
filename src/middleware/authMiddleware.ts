import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

export interface AuthRequest extends Request {
    user?: {
        id: number;
        role_id: number;
        email: string;
    };
}

export const verifyToken = (req: AuthRequest, res: Response, next: NextFunction) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];
    if (!token) return res.status(401).json({ message: 'Token akses tidak ditemukan!' });

    jwt.verify(token, process.env.JWT_SECRET as string, (err, user) => {
        if (err) return res.status(403).json({ message: 'Token tidak valid / kedaluwarsa!' });
        req.user = user as any;
        next();
    });
};

export const verifyAdmin = (req: AuthRequest, res: Response, next: NextFunction) => {
    if (req.user?.role_id !== 1) {
        return res.status(403).json({ message: 'Akses ditolak! Khusus Admin.' });
    }
    next();
};