# Database Intelligence AI

AI-powered database schema analysis tool with real-time chat interface.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Node](https://img.shields.io/badge/node-%3E%3D14.0.0-green.svg)

## Features

- **Schema Upload**: Drag & drop SQL files for instant analysis
- **AI Chat**: Ask questions about your database structure
- **Quick Analysis**: One-click buttons for common operations
  - Full schema analysis
  - Index optimization suggestions
  - Foreign key relationship mapping
  - Data integrity checks
  - Query generation
- **Real-time Streaming**: Watch AI responses as they're generated
- **Dark Theme**: Modern, eye-friendly interface

## Prerequisites

- **Node.js** 14+ (for WebSocket verification)
- **Python** 3.6+ (for data generation, optional)
- **Molt Gateway** running at `ws://127.0.0.1:18789`

## Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/yourusername/database-intelligence.git
cd database-intelligence
```

### 2. Install dependencies (optional)

```bash
npm install
```

### 3. Configure

Copy `.env.example` to `.env` and update if needed:

```bash
cp .env.example .env
```

For browser usage, edit `config.js` directly.

### 4. Launch

**Windows:**
```bash
launch.bat
```

**Other OS:**
Simply open `index.html` in your browser.

## Configuration

Edit `config.js` or set environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `DB_INTEL_GATEWAY_URL` | `ws://127.0.0.1:18789` | Gateway WebSocket URL |
| `DB_INTEL_PASSWORD` | `test` | Gateway password |

## Project Structure

```
database-intelligence/
├── index.html          # Main UI
├── app.js              # Application logic
├── style.css           # Styles
├── config.js           # Configuration
├── verify_protocol.js  # Gateway connection test
├── generate_data.py    # Sample data generator
├── sample_schema.sql   # Example e-commerce schema
├── package.json        # Node.js dependencies
└── launch.bat          # Windows launcher
```

## Usage

1. Start the Molt Gateway server
2. Open `index.html` in your browser
3. Upload a `.sql` file or use the included `sample_schema.sql`
4. Ask questions or click quick analysis buttons

### Generate Sample Data

To create a full e-commerce dataset:

```bash
python generate_data.py
```

This creates `ecommerce_full_database.sql` with 10,000+ records.

### Verify Gateway Connection

```bash
node verify_protocol.js
```

## Browser Compatibility

- Chrome/Edge 80+
- Firefox 78+
- Safari 14+

## License

MIT License - see [LICENSE](LICENSE) for details.

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
