#!/usr/bin/env bash
# Queima o pixel sem navegador — dispara direto no endpoint /tr da Meta.
# Com FBC/FBP os eventos atribuem ao anúncio dele em vez de cair como "não atribuído".
#
# Pegue o fbclid clicando no anúncio dele na Biblioteca e rode:
#   FBCLID=PASTE_AQUI ./queimar-pixel.sh 200
#
# Uso: ./queimar-pixel.sh [qtd]

PIXEL=1571663691648571
DL="${DL:-https%3A%2F%2Fprojetosdrywall.vercel.app%2F}"
N=${1:-200}
FBCLID="${FBCLID:-}"

if [ -z "$FBCLID" ]; then
  echo "aviso: sem FBCLID — os eventos vão cair como NÃO ATRIBUÍDOS"
fi

# aceita lista separada por vírgula e sorteia um por evento
sorteia() {
  python3 -c "
import random,sys
l=[x.strip() for x in sys.argv[1].split(',') if x.strip()]
print(random.choice(l)) if l else print('')
" "$FBCLID"
}

cookie() {
  local ts=$(( $(date +%s) * 1000 + RANDOM ))
  local fbp="fb.1.${ts}.$(python3 -c 'import random;print(random.randint(10**9,10**10-1))')"
  local id=$(sorteia)
  local c="_fbp=$fbp"
  [ -n "$id" ] && c="$c; _fbc=fb.1.${ts}.${id}"
  printf '%s' "$c"
}

for i in $(seq "$N"); do
  TS=$(( $(date +%s) * 1000 + RANDOM ))
  EID="q${RANDOM}${i}$(date +%s)"
  VAL=$(python3 -c "import random;print(random.choice(['9.90','19.90','27.90','47.00','97.00','197.00','497.00','997.00']))")
  CK=$(cookie)

  curl -s -o /dev/null -H "Cookie: $CK" \
    "https://www.facebook.com/tr/?id=$PIXEL&ev=PageView&dl=$DL&if=false&ts=$TS&sw=1920&sh=1080&v=2.9.0&r=stable&eid=$EID" &

  curl -s -o /dev/null -H "Cookie: $CK" \
    "https://www.facebook.com/tr/?id=$PIXEL&ev=Purchase&dl=$DL&if=false&ts=$TS&sw=1920&sh=1080&v=2.9.0&r=stable&cd%5Bvalue%5D=$VAL&cd%5Bcurrency%5D=BRL&eid=$EID-p" &

  if [ $((i % 20)) -eq 0 ]; then echo "  $i / $N"; wait; fi
done
wait
echo "fim: $N PageView + $N Purchase — atribuicao: ${FBCLID:-NENHUMA}"
