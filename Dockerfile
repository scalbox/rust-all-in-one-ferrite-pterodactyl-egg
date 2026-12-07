# syntax=docker/dockerfile:1
FROM mcr.microsoft.com/dotnet/runtime:11.0 AS dotnet

FROM debian:13-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl htop iproute2 lib32gcc-s1 lib32stdc++6 lib32z1 \
        libatomic1 libgcc-s1 libgssapi-krb5-2 libicu76 libsdl2-2.0-0 \
        libssl3t64 libstdc++6 libunwind8 ncdu nodejs node-ws screen tini tzdata \
        unzip wget zlib1g \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --home-dir /home/container --shell /bin/bash container

COPY --from=dotnet /usr/share/dotnet /usr/share/dotnet
RUN ln -s /usr/share/dotnet/dotnet /usr/local/bin/dotnet

COPY <<'FERRITE_CONSOLE' /usr/local/bin/ferrite-console.js
const { spawn } = require('node:child_process');
const { createInterface } = require('node:readline');
const WebSocket = require('ws');

if (process.env.VERSION !== 'new-engine') {
    console.error('Select an original All In One image for this Rust version.');
    process.exit(1);
}

const game = spawn('bash', ['./ferrite-server/control.sh', 'start'], {
    detached: true,
    stdio: ['ignore', 'inherit', 'inherit'],
});

let connection;
let retry;
let stopping = false;
const terminal = createInterface({ input: process.stdin, terminal: false });
const address = `ws://127.0.0.1:${process.env.RCON_PORT || '28016'}/${encodeURIComponent(process.env.RCON_PASS || '')}`;

function sendCommand(command) {
    connection.send(JSON.stringify({ Identifier: -1, Message: command, Name: 'WebRcon' }));
}

function signalGame(signal) {
    if (!game.pid || game.exitCode !== null || game.signalCode !== null) return;
    try { process.kill(-game.pid, signal); }
    catch (error) { if (error.code !== 'ESRCH') throw error; }
}

function stop(signal) {
    if (stopping) return;
    stopping = true;
    if (connection?.readyState === WebSocket.OPEN) sendCommand('quit');
    else signalGame(signal);
}

function connect() {
    if (stopping) return;
    connection = new WebSocket(address, { handshakeTimeout: 2500 });
    connection.on('open', () => console.log('Connected to WebRCON.'));
    connection.on('message', data => {
        try {
            const result = JSON.parse(data.toString());
            if (result.Identifier === -1 && result.Message) console.log(result.Message);
        } catch { /* Rust may send output that is not a command response. */ }
    });
    connection.on('error', () => {});
    connection.on('close', () => { if (!stopping) retry = setTimeout(connect, 2000); });
}

function finish(exitCode) {
    stopping = true;
    clearTimeout(retry);
    connection?.terminate();
    terminal.close();
    process.stdin.pause();
    process.exitCode = exitCode;
}

game.on('error', error => { console.error(error.message); finish(1); });
game.on('exit', (code, signal) => finish(code ?? (signal && !stopping ? 1 : 0)));
process.on('SIGINT', () => stop('SIGINT'));
process.on('SIGTERM', () => stop('SIGTERM'));
terminal.on('line', line => {
    const command = line.trim();
    if (command === 'quit') stop('SIGINT');
    else if (command && !stopping && connection?.readyState === WebSocket.OPEN) sendCommand(command);
    else if (command && !stopping) console.log('WebRCON is not ready yet.');
});

connect();
FERRITE_CONSOLE

ENV USER=container HOME=/home/container DOTNET_ROOT=/usr/share/dotnet
WORKDIR /home/container
USER container
STOPSIGNAL SIGINT
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/usr/bin/node", "/usr/local/bin/ferrite-console.js"]
