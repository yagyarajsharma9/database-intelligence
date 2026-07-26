/**
 * Database Intelligence AI - Configuration
 * Edit these values for your environment
 */

const config = {
  // Gateway connection
  gatewayUrl: process.env.DB_INTEL_GATEWAY_URL || 'ws://127.0.0.1:18789',
  
  // Authentication (set via environment variables in production)
  password: process.env.DB_INTEL_PASSWORD || 'test',
  
  // Client identification
  clientId: 'openclaw-control-ui',
  clientVersion: '2026.1.29',
  
  // Session settings
  sessionPrefix: 'db-',
  
  // UI settings
  maxSchemaSize: 120000, // Max chars to send as context
};

// For browser usage, also expose as window config
if (typeof window !== 'undefined') {
  window.appConfig = config;
}

// For Node.js usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = config;
}
