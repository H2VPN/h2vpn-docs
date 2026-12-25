#!/usr/bin/env bash
set -u

HOSTS=(
  "gemini.google.com"
  "generativelanguage.googleapis.com"
  "claude.ai"
  "api.anthropic.com"
  "chatgpt.com"
  "api.openai.com"
  "grok.com"
  "perplexity.ai"
)

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl is required." >&2
  exit 2
fi

resolve_ip() {
  local host="$1"
  if command -v dig >/dev/null 2>&1; then
    dig +short A "$host" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1
  elif command -v nslookup >/dev/null 2>&1; then
    nslookup "$host" 2>/dev/null | awk '/^Address: / {print $2}' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | tail -n 1
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c "import socket,sys; print(socket.gethostbyname(sys.argv[1]))" "$host" 2>/dev/null || true
  fi
}

printf "%-35s %-16s %-10s %-8s %-8s\n" "HOST" "DNS_IP" "DNS_OK" "HTTP" "TTFB_S"
printf "%-35s %-16s %-10s %-8s %-8s\n" "-----------------------------------" "----------------" "----------" "--------" "--------"

for host in "${HOSTS[@]}"; do
  ip="$(resolve_ip "$host" || true)"
  if [ -z "$ip" ]; then
    dns_state="NO_DNS"
    ip="-"
  elif [ "$ip" = "0.0.0.0" ] || [ "$ip" = "127.0.0.1" ]; then
    dns_state="SINKHOLE"
  else
    dns_state="OK"
  fi

  probe="$(curl -sS -o /dev/null --connect-timeout 5 --max-time 8 -w '%{http_code} %{time_starttransfer}' "https://${host}/" 2>/dev/null || echo "ERR -")"
  http_code="$(printf "%s" "$probe" | awk '{print $1}')"
  ttfb="$(printf "%s" "$probe" | awk '{print $2}')"

  printf "%-35s %-16s %-10s %-8s %-8s\n" "$host" "$ip" "$dns_state" "$http_code" "$ttfb"
done

exit 0
