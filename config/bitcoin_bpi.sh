#!/usr/bin/env bash
mkdir -p "$HOME/.sysinfo"
while true; do
  price=$(curl -fsS --max-time 15 'https://api.coinbase.com/v2/prices/BTC-USD/spot' | jq -r '.data.amount // empty')
  if [ -n "$price" ]; then
    printf 'BTC: $%s\n' "$price" > "$HOME/.sysinfo/bitcoin"
  else
    printf 'BTC: unavailable\n' > "$HOME/.sysinfo/bitcoin"
  fi
  sleep 60
done
