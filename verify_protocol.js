const WebSocket = require('ws');
const config = require('./config.js');

const gatewayUrl = config.gatewayUrl;
const password = config.password;
const sessionKey = 'internal-test-' + Math.random().toString(36).substring(7);

console.log('--- Molt Protocol Verification ---');
console.log(`Connecting to ${gatewayUrl}...`);

const ws = new WebSocket(gatewayUrl);

ws.on('open', () => {
    console.log('✅ WebSocket Connected');

    // Auth frame
    const authFrame = {
        type: 'req',
        id: 'auth-test',
        method: 'connect',
        params: {
            minProtocol: 3,
            maxProtocol: 3,
            client: {
                id: 'openclaw-control-ui',
                version: '2026.1.29',
                platform: 'internal-test',
                mode: 'webchat'
            },
            auth: { password },
            role: 'operator',
            scopes: ["operator.admin", "operator.approvals", "operator.pairing"],
            userAgent: 'Antigravity Internal Test'
        }
    };

    console.log('Sending Auth frame...');
    ws.send(JSON.stringify(authFrame));
});

ws.on('message', (data) => {
    const frame = JSON.parse(data);

    if (frame.type === 'res') {
        if (frame.ok) {
            if (frame.id === 'auth-test') {
                console.log('✅ Authentication Successful!');

                // Send a test chat message
                const chatFrame = {
                    type: 'req',
                    id: 'chat-test',
                    method: 'chat.send',
                    params: {
                        sessionKey: sessionKey,
                        message: 'System Check: Are you operational? Respond with name only.',
                        idempotencyKey: 'test-run-' + Date.now(),
                        deliver: false
                    }
                };

                console.log('Sending Chat Request...');
                ws.send(JSON.stringify(chatFrame));
            }
        } else {
            console.error('❌ Error response:', frame.error);
            process.exit(1);
        }
    } else if (frame.type === 'event') {
        if (frame.event === 'chat' || frame.event === 'agent') {
            const payload = frame.payload;
            if (payload.state === 'delta') {
                const message = payload.message;
                const text = (Array.isArray(message?.content)
                    ? message.content.find(c => c.type === 'text')?.text
                    : message?.text) || '';
                process.stdout.write(text);
            } else if (payload.state === 'final') {
                console.log('\n✅ Response Complete');
                ws.close();
                process.exit(0);
            }
        }
    }
});

ws.on('error', (err) => {
    console.error('❌ Connection Error:', err.message);
    process.exit(1);
});

// 60s timeout
setTimeout(() => {
    console.error('\n❌ Timeout waiting for AI response');
    process.exit(1);
}, 60000);
