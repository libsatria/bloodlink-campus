// ============================================================
// logger.js - Simple logger untuk development
// ============================================================

const NODE_ENV = process.env.NODE_ENV || 'development';

const colors = {
    reset: '\x1b[0m',
    red: '\x1b[31m',
    green: '\x1b[32m',
    yellow: '\x1b[33m',
    blue: '\x1b[34m',
    magenta: '\x1b[35m',
    cyan: '\x1b[36m',
    gray: '\x1b[90m'
};

function timestamp() {
    return new Date().toISOString().replace('T', ' ').substring(0, 19);
}

const logger = {
    info: (msg) => {
        if (NODE_ENV !== 'test') {
            console.log(`${colors.gray}[${timestamp()}]${colors.reset} ${colors.green}INFO${colors.reset}  ${msg}`);
        }
    },

    request: (msg) => {
        if (NODE_ENV !== 'test') {
            console.log(`${colors.gray}[${timestamp()}]${colors.reset} ${colors.cyan}REQ${colors.reset}    ${msg}`);
        }
    },

    warn: (msg) => {
        console.warn(`${colors.gray}[${timestamp()}]${colors.reset} ${colors.yellow}WARN${colors.reset}  ${msg}`);
    },

    error: (msg, err) => {
        console.error(`${colors.gray}[${timestamp()}]${colors.reset} ${colors.red}ERROR${colors.reset} ${msg}`);
        if (NODE_ENV === 'development' && err && err.stack) {
            console.error(colors.gray + err.stack + colors.reset);
        }
    },

    debug: (msg) => {
        if (NODE_ENV === 'development') {
            console.log(`${colors.gray}[${timestamp()}]${colors.reset} ${colors.magenta}DEBUG${colors.reset} ${msg}`);
        }
    }
};

module.exports = logger;
