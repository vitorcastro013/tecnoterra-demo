#!/bin/bash
# Mantém o túnel grátis (serveo.net; o localhost.run trocava de endereço a cada 20 min) da demonstração no ar e atualiza o link fixo
# https://vitorcastro013.github.io/tecnoterra-demo/ sempre que o endereço do túnel muda.
REPO=vitorcastro013/tecnoterra-demo
atualiza() {
  local url="$1" sha
  sha=$(gh api repos/$REPO/contents/destino.txt --jq .sha 2>/dev/null)
  gh api -X PUT repos/$REPO/contents/destino.txt -f message="destino" \
    -f content="$(printf '%s\n' "$url" | base64)" -f sha="$sha" >/dev/null && echo "$(date '+%H:%M:%S') link aponta pra $url"
}
while true; do
  ssh -i ~/.ssh/tecnoterra_tunel -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new \
      -o ServerAliveInterval=20 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes \
      -R 80:127.0.0.1:8840 serveo.net 2>&1 |
  while IFS= read -r linha; do
    url=$(printf '%s' "$linha" | grep -o 'https://[a-z0-9-]*\.serveousercontent\.com' | head -1)
    [ -n "$url" ] && atualiza "$url"
  done
  echo "$(date '+%H:%M:%S') túnel caiu, reconectando"
  sleep 5
done
