import Foundation
import Network
import Darwin

/// Lightweight native local Wi-Fi companion server (Apple Network.framework).
/// When toggled ON inside iPhone Settings, lets you open a clean dark control page
/// in Safari on your MacBook Air M2 over the same Wi-Fi — ZERO Mac app needed!
@MainActor
public final class LocalCompanionServer: ObservableObject {
    @Published public private(set) var isRunning: Bool = false
    @Published public private(set) var serverURLString: String? = nil

    public var onIncrement: (() -> Void)?
    public var onUndo: (() -> Void)?
    public var onReset: (() -> Void)?
    public var onSelectTarget: ((Int) -> Void)?
    public var onSelectMantra: ((UUID) -> Void)?
    public var stateJSONProvider: (() -> Data)?

    private var listener: NWListener?
    private let queue = DispatchQueue(label: "com.japcounter.companion", qos: .userInitiated)
    private let port: UInt16 = 8080

    public init() {}

    public func start() {
        guard !isRunning else { return }
        do {
            let params = NWParameters.tcp
            params.allowLocalEndpointReuse = true
            let nwPort = NWEndpoint.Port(rawValue: port)!
            let newListener = try NWListener(using: params, on: nwPort)

            newListener.stateUpdateHandler = { [weak self] state in
                Task { @MainActor in
                    guard let self else { return }
                    switch state {
                    case .ready:
                        self.isRunning = true
                        if let ip = Self.localWiFiIPAddress() {
                            self.serverURLString = "http://\(ip):\(self.port)"
                        } else {
                            self.serverURLString = "http://localhost:\(self.port)"
                        }
                    case .failed, .cancelled:
                        self.isRunning = false
                        self.serverURLString = nil
                    default:
                        break
                    }
                }
            }

            newListener.newConnectionHandler = { [weak self] connection in
                self?.handleConnection(connection)
            }

            self.listener = newListener
            newListener.start(queue: queue)
        } catch {
            self.isRunning = false
            self.serverURLString = nil
        }
    }

    public func stop() {
        listener?.cancel()
        listener = nil
        isRunning = false
        serverURLString = nil
    }

    private nonisolated func handleConnection(_ connection: NWConnection) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 16_384) { [weak self] data, _, _, _ in
            guard let self, let data, let request = String(data: data, encoding: .utf8) else {
                connection.cancel()
                return
            }
            let firstLine = request.split(separator: "\r\n").first ?? ""
            let parts = firstLine.split(separator: " ")
            guard parts.count >= 2 else {
                connection.cancel()
                return
            }
            let method = String(parts[0])
            let fullPath = String(parts[1])
            let comps = URLComponents(string: "http://local\(fullPath)")
            let path = comps?.path ?? fullPath

            Task { @MainActor in
                let response = self.route(method: method, path: path, queryItems: comps?.queryItems ?? [])
                connection.send(content: response, completion: .contentProcessed { _ in
                    connection.cancel()
                })
            }
        }
    }

    private func route(method: String, path: String, queryItems: [URLQueryItem]) -> Data {
        switch (method, path) {
        case ("GET", "/"), ("GET", "/index.html"):
            return httpResponse(status: "200 OK", contentType: "text/html; charset=utf-8", body: Data(Self.companionHTML.utf8))
        case ("GET", "/api/state"):
            let body = stateJSONProvider?() ?? Data("{}".utf8)
            return httpResponse(status: "200 OK", contentType: "application/json", body: body)
        case ("POST", "/api/count"):
            onIncrement?()
            return httpResponse(status: "200 OK", contentType: "application/json", body: stateJSONProvider?() ?? Data("{}".utf8))
        case ("POST", "/api/undo"):
            onUndo?()
            return httpResponse(status: "200 OK", contentType: "application/json", body: stateJSONProvider?() ?? Data("{}".utf8))
        case ("POST", "/api/reset"):
            onReset?()
            return httpResponse(status: "200 OK", contentType: "application/json", body: stateJSONProvider?() ?? Data("{}".utf8))
        case ("POST", "/api/target"):
            if let raw = queryItems.first(where: { $0.name == "value" })?.value, let v = Int(raw), v >= 1 {
                onSelectTarget?(v)
            }
            return httpResponse(status: "200 OK", contentType: "application/json", body: stateJSONProvider?() ?? Data("{}".utf8))
        case ("POST", "/api/mantra"):
            if let raw = queryItems.first(where: { $0.name == "id" })?.value, let id = UUID(uuidString: raw) {
                onSelectMantra?(id)
            }
            return httpResponse(status: "200 OK", contentType: "application/json", body: stateJSONProvider?() ?? Data("{}".utf8))
        default:
            return httpResponse(status: "404 Not Found", contentType: "text/plain", body: Data("Not Found".utf8))
        }
    }

    private func httpResponse(status: String, contentType: String, body: Data) -> Data {
        var header = "HTTP/1.1 \(status)\r\n"
        header += "Content-Type: \(contentType)\r\n"
        header += "Content-Length: \(body.count)\r\n"
        header += "Cache-Control: no-store\r\n"
        header += "Connection: close\r\n\r\n"
        var out = Data(header.utf8)
        out.append(body)
        return out
    }

    /// Finds the iPhone's local Wi-Fi IPv4 address (`en0`).
    public static func localWiFiIPAddress() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let current = ptr {
            let interface = current.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                if name == "en0" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface.ifa_addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                                &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST)
                    address = String(cString: hostname)
                    break
                }
            }
            ptr = interface.ifa_next
        }
        return address
    }

    private static let companionHTML = #"""
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Jap Counter — Wi-Fi Companion</title>
<style>
  :root { color-scheme: dark; }
  body {
    margin: 0; min-height: 100vh; display: flex; flex-direction: column;
    align-items: center; justify-content: center; padding: 24px;
    background: radial-gradient(circle at 50% 25%, #1d1138 0%, #080711 65%);
    color: #fff; font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", sans-serif;
  }
  .card {
    width: min(440px, 100%); background: rgba(21, 18, 38, 0.88);
    border: 1px solid rgba(216, 180, 254, 0.2); border-radius: 26px;
    padding: 28px 24px; text-align: center; box-shadow: 0 24px 60px rgba(0,0,0,0.55);
  }
  .title { font-size: 20px; font-weight: 700; margin: 0; }
  .sub { font-size: 12px; color: #a5a0b8; margin: 4px 0 14px; }
  .script { font-size: 15px; color: #d8b4fe; margin-bottom: 18px; min-height: 22px; }
  .ring-btn {
    width: 220px; height: 220px; border-radius: 50%; border: 3px solid rgba(192,132,252,0.75);
    background: radial-gradient(circle, #140f28 0%, #0a0814 100%);
    color: #fff; cursor: pointer; display: inline-flex; flex-direction: column;
    align-items: center; justify-content: center;
    box-shadow: 0 0 42px rgba(168,85,247,0.35), inset 0 0 24px rgba(168,85,247,0.18);
    transition: transform 0.1s ease;
  }
  .ring-btn:active { transform: scale(0.96); }
  .round { font-size: 10px; letter-spacing: 1.8px; color: rgba(216,180,254,0.78); margin-bottom: 4px; }
  .count { font-size: 64px; font-weight: 700; line-height: 1; font-variant-numeric: tabular-nums; }
  .target { font-size: 18px; color: #a5a0b8; margin-top: 6px; }
  .stats { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px; margin: 20px 0 14px; }
  .stat { background: rgba(255,255,255,0.05); border-radius: 14px; padding: 10px; }
  .stat b { display: block; font-size: 18px; }
  .stat span { font-size: 11px; color: #a5a0b8; }
  .row { display: flex; gap: 10px; justify-content: center; margin-top: 12px; flex-wrap: wrap; }
  button.ctrl, select {
    background: rgba(255,255,255,0.08); color: #fff; border: 1px solid rgba(216,180,254,0.22);
    border-radius: 12px; padding: 10px 14px; font-size: 13px; cursor: pointer; font-weight: 600;
  }
  button.pill { padding: 6px 11px; border-radius: 999px; font-size: 12px; }
  button.pill.active { background: linear-gradient(90deg,#9333ea,#7e22ce); border-color: #d8b4fe; }
  .hint { font-size: 11px; color: #8c86a3; margin-top: 14px; }
</style>
</head>
<body>
  <div class="card">
    <h1 class="title">Jap Counter</h1>
    <div class="sub">Live Wi-Fi Companion · Connected to iPhone</div>
    <div class="script" id="script"></div>
    <button class="ring-btn" onclick="act('/api/count')">
      <div class="round" id="round">ROUND 1</div>
      <div class="count" id="count">0</div>
      <div class="target" id="target">/ 108</div>
    </button>
    <div class="stats">
      <div class="stat"><b id="rem">108</b><span>Remaining</span></div>
      <div class="stat"><b id="today">0</b><span>Today</span></div>
      <div class="stat"><b id="streak">0d</b><span>Streak</span></div>
    </div>
    <div class="row" id="targets"></div>
    <div class="row">
      <select id="mantra" onchange="act('/api/mantra?id=' + this.value)"></select>
      <button class="ctrl" onclick="act('/api/undo')">Undo</button>
      <button class="ctrl" onclick="if(confirm('Reset current count to 0?')) act('/api/reset')">Reset</button>
    </div>
    <div class="hint">Tip: Press <b>Space</b> to chant · <b>Z</b> to Undo</div>
  </div>
<script>
const presets = [11, 21, 51, 108, 216, 1008];
function render(s) {
  document.getElementById('count').textContent = s.currentCount;
  document.getElementById('target').textContent = '/ ' + s.targetCount;
  document.getElementById('round').textContent = 'ROUND ' + (s.roundsToday + 1);
  document.getElementById('rem').textContent = Math.max(0, s.targetCount - s.currentCount);
  document.getElementById('today').textContent = s.totalToday;
  document.getElementById('streak').textContent = s.streak + 'd';
  document.getElementById('script').textContent = s.scriptText || s.mantraName;
  const tWrap = document.getElementById('targets');
  tWrap.innerHTML = presets.map(v => `<button class="ctrl pill ${v===s.targetCount?'active':''}" onclick="act('/api/target?value=${v}')">${v}</button>`).join('');
  const sel = document.getElementById('mantra');
  if (sel.options.length !== s.mantras.length) {
    sel.innerHTML = s.mantras.map(m => `<option value="${m.id}">${m.name}</option>`).join('');
  }
  sel.value = s.selectedMantraID;
}
async function act(url) {
  const r = await fetch(url, { method: 'POST' });
  render(await r.json());
}
async function poll() {
  try {
    const r = await fetch('/api/state', { cache: 'no-store' });
    render(await r.json());
  } catch (e) {}
}
window.addEventListener('keydown', e => {
  if (e.code === 'Space') { e.preventDefault(); act('/api/count'); }
  else if (e.key.toLowerCase() === 'z' && !e.metaKey && !e.ctrlKey) act('/api/undo');
});
poll();
setInterval(poll, 1200);
</script>
</body>
</html>
"""#
}
