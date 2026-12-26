# How Deep Packet Inspection (DPI) Works in Modern ISP Networks

*Educational note: this article is a vendor-neutral, network-engineering reference on how Deep Packet Inspection (DPI) middleboxes inspect packets across OSI layers L3–L7. It does not provide circumvention or bypass instructions.*

When a developer sees `ERR_CONNECTION_RESET`, a stalled TLS handshake, or an HTTP/3 fallback to TCP, the root cause is often not the origin server at all — it is a **Deep Packet Inspection (DPI)** middlebox sitting inline on a corporate NGFW, mobile carrier gateway, or ISP transit link.

Understanding how DPI inspects packets layer by layer saves hours when debugging flaky APIs, streaming AI connections (SSE/WebSockets), or intermittent timeouts across different ISPs.

---

## 1. Router vs. Inline DPI Middlebox

A standard L3 router only inspects the IP header (source IP, destination IP, TTL) and forwards packets according to its BGP/RIB table.

A **DPI appliance** sits *inline* (or receives a mirrored TAP feed with an out-of-band packet injector) and maintains per-flow state across layers **L3 → L4 → L7**:

```text
Client ──▶ [ L3/L4 IP & Port ] ──▶ [ DNS / L7 Parser ] ──▶ [ State & Heuristics ] ──▶ Origin
                                          │
                                          ├─▶ Allow
                                          ├─▶ Silent Drop (timeout)
                                          ├─▶ TCP RST Injection (reset)
                                          └─▶ Rate-Limit / Window Throttle
```

Mobile carriers use DPI for zero-rating, video pacing, and CGNAT policy; enterprise NGFWs use it for DLP and malware containment; national ISP gateways use it for traffic classification and regulatory filtering.

---

## 2. Layer 1 — IP, Port & ASN Filtering (L3/L4)

The cheapest check is matching destination IP prefixes and TCP/UDP port numbers:
- **Silent drop:** packets are discarded without an ICMP unreachable reply, resulting in a 15–30 second `Connection timed out`.
- **Collateral impact on shared CDNs:** because thousands of unrelated SaaS apps and APIs share the same Cloudflare, Fastly, or AWS IP ranges, modern middleboxes rarely rely on coarse IP blocking alone and push decisions up to L7.

---

## 3. Layer 2 — Plaintext DNS Inspection (UDP/53)

Before TCP or QUIC even starts, the OS queries DNS. Standard DNS over `UDP/53` is unencrypted, allowing any on-path resolver or middlebox to:
- return a sinkhole address (`0.0.0.0` or `127.0.0.1`),
- inject `NXDOMAIN`, or
- return a captive/redirect IP.

In our day-to-day server diagnostics, we also see misconfigured hosting provider resolvers (`systemd-resolved` / `/etc/resolv.conf`) returning `0.0.0.0` for specific AI domains even when the network path itself is completely open. Always test DNS resolution first (`dig +short gemini.google.com`).

---

## 4. Layer 3 — Why HTTPS Still Exposes Metadata (`TLS ClientHello` & SNI)

TLS encrypts the HTTP headers, URL paths, cookies, and payload — an inline middlebox cannot read your prompt or JSON body without a trusted MITM root certificate installed on the device.

However, the very first flight of a TLS 1.2 or TLS 1.3 handshake (`ClientHello`) is sent in cleartext and carries two high-signal fields:
1. **SNI (Server Name Indication):** the exact target hostname (e.g., `api.anthropic.com`), required so multi-tenant servers know which certificate to present.
2. **Client TLS fingerprint (JA3 / JA4):** the ordered list of cipher suites, TLS extensions, supported groups, and ALPN tokens (`h2`, `http/1.1`). A middlebox can immediately distinguish Chrome from `curl`, Python `requests`, or a custom Go/Rust client.

---

## 5. Layer 4 — TCP RST Injection vs. 16 KB Throttling

Once an L7 rule matches a flow, DPI systems typically react in one of three ways — each producing a distinct diagnostic signature:

| Mechanism | What Happens on the Wire | Client Symptom |
|---|---|---|
| **TCP RST Injection** | Middlebox injects a forged TCP `RST` packet with the current sequence number toward client and/or server | Instant `ERR_CONNECTION_RESET` or `Connection reset by peer` |
| **Silent Drop** | Subsequent packets in the matched flow are dropped silently | Hang for 15–30s, then `ERR_TIMED_OUT` |
| **Window / Byte Throttling** | Handshake succeeds, then throughput is throttled or stalled after the first ~16–32 KB | Page headers load, then assets or SSE/WebSocket streams freeze |

---

## 6. Layer 5 — QUIC (HTTP/3), Entropy Analysis & Active Probing

Modern browsers and mobile SDKs prefer **QUIC over UDP/443** (HTTP/3). Although QUIC encrypts transport headers, RFC 9001 specifies a fixed initial salt derived from the Connection ID to protect `QUIC Initial` packets — meaning any on-path DPI parser can still decode the embedded `TLS ClientHello` and extract the SNI.

Beyond explicit protocol parsers, enterprise NGFWs and modern telecom DPI boxes apply two statistical/active layers:
- **First-packet entropy & packet-size heuristics:** flows that begin with high-entropy random bytes and no recognizable protocol header stand out immediately in flow telemetry.
- **Active probing:** when a middlebox flags an unrecognized server endpoint, an out-of-band prober may open a short synthetic connection to that `IP:port` to observe whether it responds like a standard web service.

---

## 7. Quick Diagnostic Checklist: Separating Middlebox Drops from Origin Blocks

When an API or AI service fails, check each layer independently before blaming the destination:

1. **DNS check:** Does `dig +short <host>` return a real IP, or `0.0.0.0` / `NXDOMAIN`?
2. **IPv4 vs. IPv6 split:** Compare `curl -4` and `curl -6` — dual-stack networks frequently route IPv6 along a completely different path than IPv4.
3. **Handshake vs. HTTP status:** Run `curl -svo /dev/null --max-time 8 https://api.openai.com/v1/models`:
   - Fails *before* TLS finishes (`Connection reset` / `timed out`) → network/middlebox/firewall issue.
   - Completes TLS and returns `HTTP 403` or `HTTP 451` → network path succeeded; the origin or CDN rejected the client IP's region/ASN reputation.

We published a zero-dependency MIT Bash diagnostic script that checks DNS, dual-stack IPv4/IPv6 egress, and live HTTPS status across major AI endpoints in ~5 seconds:

```bash
curl -fsSL https://raw.githubusercontent.com/H2VPN/ai-endpoint-check/main/ai-endpoint-check.sh | bash
```

- **Open-source checker (MIT):** [github.com/H2VPN/ai-endpoint-check](https://github.com/H2VPN/ai-endpoint-check)
- **Engineering docs & protocol notes:** [github.com/H2VPN/h2vpn-docs](https://github.com/H2VPN/h2vpn-docs) ([web version](https://h2vpn.github.io/h2vpn-docs/))

What is the weirdest middlebox or TLS/QUIC interference bug you have had to debug in production? Drop it in the comments.
