/**
 * Database Intelligence AI - Configuration
 * Edit these values for your environment
 */

const config = {
  // Gateway connection
  gatewayUrl: 'ws://127.0.0.1:18789',

  // Authentication (change this for production)
  password: 'test',

  // Client identification
  clientId: 'openclaw-control-ui',
  clientVersion: '2026.1.29',

  // Session settings
  sessionPrefix: 'db-',

  // Limits
  maxSchemaSize: 120000,
  maxMessageLength: 50000,
  maxReconnectAttempts: 10,
  reconnectBaseDelay: 1000,

  // Debug mode (set to false for production)
  debug: false,
};

// For browser usage
if (typeof window !== 'undefined') {
  window.appConfig = config;
}

// For Node.js usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = config;
}
