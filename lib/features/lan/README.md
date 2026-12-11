# Hotspot / Local Wi-Fi Multiplayer Module

**Author & Credit:** Zyad Wael ([ZyadWKhedr](https://github.com/ZyadWKhedr))

This module enables zero-internet, peer-to-peer chess matches between two nearby devices on the same Wi-Fi network or personal hotspot.

## Architecture Overview

1. **Host Server (`data/services/local_chess_host_server.dart`)**
   - Binds a local `dart:io` `HttpServer` on `InternetAddress.anyIPv4` using an OS-assigned dynamic port.
   - Upgrades incoming `/ws` requests via `WebSocketTransformer` into a bidirectional match channel.
   - Broadcasts the room over mDNS/Zeroconf (`_gmchess._tcp`) using `bonsoir`, including host name, side preference, and time control attributes.
   - Resolves the device's local private IPv4 address (`192.168.x.x`, `10.x.x.x`, `172.16-31.x.x`) for QR code generation and manual `IP:Port` fallback.

2. **Guest Discovery & Client (`data/services/local_chess_guest_client.dart`)**
   - Discovers nearby `_gmchess._tcp` services via `BonsoirDiscovery` and lists them in real time (`LanJoinTab`).
   - Connects directly to `ws://<host>:<port>/ws` via `WebSocket.connect`.

3. **QR Code Pairing (`presentation/widgets/lan_waiting_card.dart`, `qr_scanner_sheet.dart`)**
   - **Host:** Renders a `180x180` QR code (`qr_flutter`) on a high-contrast white card encoding `{"ip":"<localIp>","port":<port>}` alongside a copyable `IP:Port` join code.
   - **Guest:** Provides a **Scan QR Code** button (`mobile_scanner`) that parses the host JSON, `ws://` URI, or `IP:Port` string and connects immediately, plus a collapsible manual `IP:Port` input when mDNS multicast is blocked by a hotspot.

4. **Match Protocol & Heartbeat (`domain/entities/lan_match_message.dart`, `presentation/providers/lan_match_provider.dart`)**
   - Typed JSON messages: `handshake`, `matchStart`, `moveMade` (UCI, FEN, and remaining clock milliseconds), `undoRequest`, `undoResponse`, `resign`, `rematchOffer`, `ping`, and `pong`.
   - Sends a `ping` every 3 seconds and flags a disconnect if no `pong`/traffic is received within 8 seconds.
   - Locks each device to its assigned color (`White` or `Black` at the bottom) with synchronized clocks and mutual undo confirmation dialogs.
