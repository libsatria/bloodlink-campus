import { createServer } from 'node:http';
import { handleAsNodeRequest } from 'cloudflare:node';
import { env } from 'cloudflare:workers';
import app from './src/app.js';

const server = createServer(app);
server.listen(3000);

export default {
    async fetch(request) {
        const url = new URL(request.url);
        const method = request.method.toUpperCase();

        let limiter = null;

        if (method === 'POST' && url.pathname === '/api/auth/login') {
            limiter = env.LOGIN_LIMITER;
        } else if (
            method === 'POST' &&
            url.pathname === '/api/auth/register'
        ) {
            limiter = env.REGISTER_LIMITER;
        }

        if (limiter) {
            const ip = request.headers.get('cf-connecting-ip') || 'unknown';

            try {
                const { success } = await limiter.limit({ key: ip });

                if (!success) {
                    return Response.json(
                        {
                            success: false,
                            message: 'Terlalu banyak percobaan. Silakan coba kembali setelah 60 detik.'
                        },
                        { status: 429 }
                    );
                }
            } catch (error) {
                console.error('Rate limiter error:', error);

                return Response.json(
                    {
                        success: false,
                        message: 'Layanan keamanan sementara tidak tersedia.'
                    },
                    { status: 503 }
                );
            }
        }

        return handleAsNodeRequest(3000, request);
    }
};
