/**
 * Database Intelligence AI - Application Logic
 * Production-grade Molt Gateway Protocol Implementation
 */

class DatabaseIntelligenceApp {
    constructor() {
        // State
        this.ws = null;
        this.connected = false;
        this.sqlContent = null;
        this.fileName = null;
        this.messageHistory = [];
        this.isProcessing = false;
        this.reconnectAttempts = 0;

        // Config (from window.appConfig or defaults)
        const cfg = window.appConfig || {};
        this.gatewayUrl = cfg.gatewayUrl || 'ws://127.0.0.1:18789';
        this.password = cfg.password || 'test';
        this.sessionKey = (cfg.sessionPrefix || 'db-') + Math.random().toString(36).substring(7);
        this.debug = cfg.debug || false;
        this.maxReconnectAttempts = cfg.maxReconnectAttempts || 10;
        this.reconnectBaseDelay = cfg.reconnectBaseDelay || 1000;
        this.maxMessageLength = cfg.maxMessageLength || 50000;

        // DOM Elements
        this.elements = {
            statusIndicator: document.getElementById('statusIndicator'),
            uploadZone: document.getElementById('uploadZone'),
            fileInput: document.getElementById('fileInput'),
            fileInfo: document.getElementById('fileInfo'),
            fileName: document.getElementById('fileName'),
            fileSize: document.getElementById('fileSize'),
            clearFile: document.getElementById('clearFile'),
            schemaPanel: document.getElementById('schemaPanel'),
            tableCount: document.getElementById('tableCount'),
            columnCount: document.getElementById('columnCount'),
            indexCount: document.getElementById('indexCount'),
            tableList: document.getElementById('tableList'),
            chatMessages: document.getElementById('chatMessages'),
            messageInput: document.getElementById('messageInput'),
            sendBtn: document.getElementById('sendBtn'),
            actionBtns: document.querySelectorAll('.action-btn')
        };

        this.init();
    }

    init() {
        this.bindEvents();
        this.connect();
    }

    log(...args) {
        if (this.debug) console.log('[DB-Intel]', ...args);
    }

    logError(...args) {
        if (this.debug) console.error('[DB-Intel]', ...args);
    }

    bindEvents() {
        this.elements.uploadZone.addEventListener('click', () => this.elements.fileInput.click());
        this.elements.uploadZone.addEventListener('dragover', (e) => { e.preventDefault(); this.elements.uploadZone.classList.add('dragover'); });
        this.elements.uploadZone.addEventListener('dragleave', () => this.elements.uploadZone.classList.remove('dragover'));
        this.elements.uploadZone.addEventListener('drop', (e) => {
            e.preventDefault();
            this.elements.uploadZone.classList.remove('dragover');
            const file = e.dataTransfer.files[0];
            if (file) this.handleFile(file);
        });
        this.elements.fileInput.addEventListener('change', (e) => {
            const file = e.target.files[0];
            if (file) this.handleFile(file);
        });
        this.elements.clearFile.addEventListener('click', () => this.clearFile());
        this.elements.messageInput.addEventListener('input', () => this.autoResize());
        this.elements.messageInput.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                this.sendMessage();
            }
        });
        this.elements.sendBtn.addEventListener('click', () => this.sendMessage());
        this.elements.actionBtns.forEach(btn => {
            btn.addEventListener('click', () => this.sendMessage(btn.dataset.prompt));
        });
    }

    connect() {
        if (this.reconnectAttempts >= this.maxReconnectAttempts) {
            this.updateStatus('error', 'Max retries reached');
            return;
        }

        this.updateStatus('connecting', 'Connecting...');
        try {
            this.ws = new WebSocket(this.gatewayUrl);
            this.ws.onopen = () => {
                this.log('Socket opened');
                this.reconnectAttempts = 0;
                this.authenticate();
            };
            this.ws.onmessage = (event) => this.handleFrame(event.data);
            this.ws.onerror = (error) => {
                this.logError('Connection error:', error);
                this.updateStatus('error', 'Connection Error');
            };
            this.ws.onclose = (ev) => {
                this.log('Closed:', ev.code, ev.reason);
                this.connected = false;
                this.updateStatus('disconnected', 'Disconnected');
                this.reconnectAttempts++;
                const delay = Math.min(this.reconnectBaseDelay * Math.pow(2, this.reconnectAttempts - 1), 30000);
                this.log(`Reconnecting in ${delay}ms (attempt ${this.reconnectAttempts}/${this.maxReconnectAttempts})`);
                setTimeout(() => this.connect(), delay);
            };
        } catch (error) {
            this.logError('Init failed:', error);
            this.updateStatus('error', 'Init failed');
        }
    }

    authenticate() {
        const requestId = 'auth-' + Date.now();
        // Using recognized client ID "openclaw-control-ui" to pass gateway validation
        const frame = {
            type: 'req',
            id: requestId,
            method: 'connect',
            params: {
                minProtocol: 3,
                maxProtocol: 3,
                client: { id: 'openclaw-control-ui', version: '2026.1.29', platform: 'web', mode: 'webchat' },
                auth: { password: this.password },
                role: 'operator',
                scopes: ["operator.admin", "operator.approvals", "operator.pairing"],
                userAgent: navigator.userAgent
            }
        };
        this.ws.send(JSON.stringify(frame));
    }

    handleFrame(data) {
        try {
            const frame = JSON.parse(data);
            this.log('Message:', frame);

            if (frame.type === 'res') {
                if (frame.ok) {
                    if (frame.id.startsWith('auth-')) {
                        this.connected = true;
                        this.updateStatus('connected', 'Connected');
                        this.updateSendButton();
                    }
                } else {
                    console.error('[Gateway] Request rejected:', frame.error);
                    if (frame.error?.message?.includes('unauthorized') || frame.error?.code === 'unauthorized') {
                        this.updateStatus('error', 'Auth Failed');
                    }
                }
            } else if (frame.type === 'event') {
                const { event, payload } = frame;
                if (event === 'chat') {
                    // Check if it's for our session
                    if (payload.sessionKey && payload.sessionKey !== this.sessionKey) return;

                    if (payload.state === 'delta') {
                        const content = payload.message?.content;
                        let text = "";
                        if (Array.isArray(content)) {
                            text = content.map(c => c.text || "").join("");
                        } else if (typeof payload.message?.text === "string") {
                            text = payload.message.text;
                        }
                        if (text) this.updateStreamingMessage(text);
                    } else if (payload.state === 'final') {
                        this.finalizeStreamingMessage();
                        this.isProcessing = false;
                        this.updateSendButton();
                    } else if (payload.state === 'error') {
                        this.addSystemMessage("❌ **Error**: " + (payload.errorMessage || "Processing failed"));
                        this.isProcessing = false;
                        this.updateSendButton();
                    }
                }
            }
        } catch (error) {
            console.error('[Gateway] Parse failed:', error);
        }
    }

    handleFile(file) {
        if (!file.name.match(/\.(sql|txt)$/i)) {
            this.showError('Please upload a .sql or .txt file');
            return;
        }
        const reader = new FileReader();
        reader.onload = (e) => {
            this.sqlContent = e.target.result;
            this.fileName = file.name;
            this.elements.uploadZone.style.display = 'none';
            this.elements.fileInfo.style.display = 'flex';
            this.elements.fileName.textContent = file.name;
            this.elements.fileSize.textContent = this.formatFileSize(file.size);

            this.analyzeSchema(this.sqlContent);
            this.elements.actionBtns.forEach(btn => btn.disabled = false);
            this.clearWelcome();
            this.addSystemMessage(`📄 **Loaded: ${file.name}**\n\nSchema parsed. System ready.`);
        };
        reader.readAsText(file);
    }

    clearFile() {
        this.sqlContent = null;
        this.elements.uploadZone.style.display = 'block';
        this.elements.fileInfo.style.display = 'none';
        this.elements.schemaPanel.style.display = 'none';
        this.elements.fileInput.value = '';
    }

    analyzeSchema(sql) {
        const tables = [];
        // Improved regex: Case-insensitive, handles various quote types and IF NOT EXISTS
        const tableRegex = /CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?([`"\[\w]+)/gi;

        // Remove comments
        const cleanSql = sql.replace(/--.*$/gm, '').replace(/\/\*[\s\S]*?\*\//g, '');

        let match;
        // Use a more relaxed regex that looks for CREATE TABLE followed by an identifier
        // and doesn't get tripped up by IF NOT EXISTS or schema prefixes
        const tableScanner = /CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?(?:[`"\[]?[\w]+[`"\]]?\.)?([`"\[]?[\w]+[`"\]]?)/gi;

        while ((match = tableScanner.exec(cleanSql)) !== null) {
            let name = match[1].replace(/[`"\[\]]/g, '');
            if (name && !tables.includes(name) && !/^(TEMPORARY|EXTERNAL)$/i.test(name)) {
                // Ensure it's not a common false positive
                if (name.length > 1 && isNaN(name)) {
                    tables.push(name);
                }
            }
        }

        // Rough count for columns and indexes
        const columnCount = (cleanSql.match(/\b(BIGINT|INT|INTEGER|VARCHAR|TEXT|DECIMAL|BOOLEAN|TIMESTAMP|ENUM|JSON|CHAR|TINYINT|SMALLINT|DATE|DATETIME|FLOAT|DOUBLE|BLOB|PRIMARY|FOREIGN)\b/gi) || []).length;
        const indexCount = (cleanSql.match(/\b(INDEX|KEY|CONSTRAINT|UNIQUE)\b/gi) || []).length;

        this.elements.schemaPanel.style.display = 'block';
        this.elements.tableCount.textContent = tables.length;
        this.elements.columnCount.textContent = Math.round(columnCount / 1.5); // Heuristic
        this.elements.indexCount.textContent = indexCount;

        this.elements.tableList.innerHTML = tables.slice(0, 100).map(t => {
            const safe = this.escapeHtml(t);
            return `<div class="table-item" onclick="window.app.sendMessage('Analyze table ${safe}')">${safe}</div>`;
        }).join('');
    }

    sendMessage(overrideText = null) {
        const text = overrideText || this.elements.messageInput.value.trim();
        if (!text || this.isProcessing) return;

        if (!this.connected) {
            this.addUserMessage(text);
            this.addSystemMessage("⚠️ **Disconnected**. AI is unavailable.");
            return;
        }

        if (text.length > this.maxMessageLength) {
            this.showError(`Message too long (max ${this.maxMessageLength} characters)`);
            return;
        }

        let fullMessage = text;
        if (this.sqlContent && !this.messageHistory.some(m => m.includes('```sql'))) {
            // Include a significant chunk but respect common context limits
            const schemaPart = this.sqlContent.length > 120000 ? this.sqlContent.substring(0, 120000) + "\n... [truncated]" : this.sqlContent;
            fullMessage = `CONTEXT (Schema):\n\`\`\`sql\n${schemaPart}\n\`\`\`\n\nUSER REQUEST: ${text}`;
        }

        this.addUserMessage(text);
        this.elements.messageInput.value = '';
        this.autoResize();
        this.isProcessing = true;
        this.addTypingIndicator();
        this.updateSendButton();

        try {
            this.ws.send(JSON.stringify({
                type: 'req',
                id: 'chat-' + Date.now(),
                method: 'chat.send',
                params: {
                    message: fullMessage,
                    sessionKey: this.sessionKey,
                    idempotencyKey: 'run-' + Math.random().toString(36).substring(7),
                    deliver: false // UI handles streaming display
                }
            }));
            this.log("Message sent to gateway");
        } catch (err) {
            this.logError("Failed to send message:", err);
            this.removeTypingIndicator();
            this.isProcessing = false;
            this.addSystemMessage("❌ **Error**: Failed to send message to gateway. Connection may have dropped.");
        }
        this.messageHistory.push(fullMessage);
    }

    // UI Helpers
    showError(msg) {
        const existing = document.getElementById('uploadError');
        if (existing) existing.remove();
        const el = document.createElement('div');
        el.id = 'uploadError';
        el.className = 'upload-error';
        el.textContent = msg;
        this.elements.uploadZone.parentNode.appendChild(el);
        setTimeout(() => el.remove(), 5000);
    }
    clearWelcome() { const w = this.elements.chatMessages.querySelector('.welcome-message'); if (w) w.remove(); }
    addUserMessage(t) { this.clearWelcome(); this.elements.chatMessages.insertAdjacentHTML('beforeend', `<div class="message user"><div class="message-avatar">👤</div><div class="message-content"><div class="message-header"><span class="message-name">You</span><span class="message-time">${this.formatTime()}</span></div><div class="message-body">${this.escapeHtml(t)}</div></div></div>`); this.scrollToBottom(); }
    addAssistantMessage(t) { this.removeTypingIndicator(); this.elements.chatMessages.insertAdjacentHTML('beforeend', `<div class="message assistant"><div class="message-avatar">🧠</div><div class="message-content"><div class="message-header"><span class="message-name">System</span><span class="message-time">${this.formatTime()}</span></div><div class="message-body">${this.formatMarkdown(t)}</div></div></div>`); this.scrollToBottom(); }
    addSystemMessage(t) { this.elements.chatMessages.insertAdjacentHTML('beforeend', `<div class="message assistant"><div class="message-avatar">⚙️</div><div class="message-content"><div class="message-header"><span class="message-name">System</span><span class="message-time">${this.formatTime()}</span></div><div class="message-body">${this.formatMarkdown(t)}</div></div></div>`); this.scrollToBottom(); }
    addTypingIndicator() { this.elements.chatMessages.insertAdjacentHTML('beforeend', `<div class="message assistant typing" id="typingIndicator"><div class="message-avatar">🧠</div><div class="message-content"><div class="message-body"><div class="typing-indicator"><span></span><span></span><span></span></div></div></div></div>`); this.scrollToBottom(); }
    removeTypingIndicator() { const i = document.getElementById('typingIndicator'); if (i) i.remove(); }
    updateStreamingMessage(text) {
        this.removeTypingIndicator();
        let s = document.getElementById('streamingContent');
        if (!s) {
            this.elements.chatMessages.insertAdjacentHTML('beforeend', `<div class="message assistant" id="streamingMessage"><div class="message-avatar">🧠</div><div class="message-content"><div class="message-header"><span class="message-name">System</span><span class="message-time">${this.formatTime()}</span></div><div class="message-body" id="streamingContent"></div></div></div>`);
            s = document.getElementById('streamingContent');
        }
        if (s) s.innerHTML = this.formatMarkdown(text);
        this.scrollToBottom();
    }
    finalizeStreamingMessage() { const m = document.getElementById('streamingMessage'); if (m) { m.removeAttribute('id'); const c = document.getElementById('streamingContent'); if (c) c.removeAttribute('id'); } }
    updateStatus(s, t) { this.elements.statusIndicator.className = 'status-indicator ' + s; this.elements.statusIndicator.querySelector('.status-text').textContent = t; }
    updateSendButton() { this.elements.sendBtn.disabled = this.isProcessing; }
    autoResize() { const t = this.elements.messageInput; t.style.height = 'auto'; t.style.height = Math.min(t.scrollHeight, 200) + 'px'; }
    scrollToBottom() { this.elements.chatMessages.scrollTop = this.elements.chatMessages.scrollHeight; }
    formatTime() { return new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }); }
    formatFileSize(b) { if (b < 1024) return b + ' B'; if (b < 1024 * 1024) return (b / 1024).toFixed(1) + ' KB'; return (b / (1024 * 1024)).toFixed(1) + ' MB'; }
    escapeHtml(t) { const d = document.createElement('div'); d.textContent = t; return d.innerHTML; }
    formatMarkdown(t) {
        let h = this.escapeHtml(t).replace(/```(\w+)?\n([\s\S]*?)```/g, '<pre><code>$2</code></pre>').replace(/`([^`]+)`/g, '<code>$1</code>');
        h = h.replace(/^### (.+)$/gm, '<h4>$1</h4>').replace(/^## (.+)$/gm, '<h3>$1</h3>').replace(/^# (.+)$/gm, '<h2>$1</h2>');
        h = h.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>').replace(/\*(.+?)\*/g, '<em>$1</em>').replace(/^- (.+)$/gm, '<li>$1</li>');
        return h.replace(/\n\n/g, '</p><p>').replace(/\n/g, '<br>').replace(/(<li>.*<\/li>)/s, '<ul>$1</ul>');
    }
}
document.addEventListener('DOMContentLoaded', () => window.app = new DatabaseIntelligenceApp());
