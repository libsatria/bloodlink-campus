import { createServer } from 'node:http';
import { handleAsNodeRequest } from 'cloudflare:node';
import { env } from 'cloudflare:workers';

let serverReady;

async function initializeServer() {
    if (!serverReady) {
        serverReady = (async () => {
            const requiredEnv = [
                'TIDB_HOST',
                'DB_USER',
                'DB_PASSWORD',
                'DB_NAME',
                'JWT_SECRET'
            ];

            const missingEnv = requiredEnv.filter(
                (key) => !env[key]
            );

            if (missingEnv.length > 0) {
                throw new Error(
                    `Konfigurasi runtime belum lengkap: ${missingEnv.join(', ')}`
                );
            }

            for (const key of requiredEnv) {
                process.env[key] = env[key];
            }

            if (env.CLIENT_URL) {
                process.env.CLIENT_URL = env.CLIENT_URL;
            }

            const { default: app } = await import('./src/app.js');

            const server = createServer(app);

            await new Promise((resolve, reject) => {
                server.once('error', reject);
                server.listen(3000, resolve);
            });

            console.log('BloodLink Campus Worker berhasil diinisialisasi.');

            return server;
        })();
    }

    return serverReady;
}

export default {
    async fetch(request) {
        await initializeServer();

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
