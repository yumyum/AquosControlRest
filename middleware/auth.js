const crypto = require('crypto');

/**
 * Bearer token authentication.
 *
 * When the API_TOKEN environment variable is set, every request must carry
 * an "Authorization: Bearer <token>" header with the same value.
 * When it is not set, requests are allowed (for trusted LAN-only use) and a
 * warning is logged at startup.
 */
function timingSafeEqual(a, b) {
    const bufA = Buffer.from(a);
    const bufB = Buffer.from(b);
    if (bufA.length !== bufB.length) {
        return false;
    }
    return crypto.timingSafeEqual(bufA, bufB);
}

function createAuthMiddleware(token) {
    if (!token) {
        console.warn('API_TOKEN is not set: authentication is disabled');
        return (req, res, next) => next();
    }
    return (req, res, next) => {
        const header = req.get('authorization') || '';
        const match = header.match(/^Bearer\s+(.+)$/i);
        if (!match || !timingSafeEqual(match[1], token)) {
            return res.status(401).send('Unauthorized');
        }
        next();
    };
}

module.exports = { createAuthMiddleware };
