#!/usr/bin/env python3
"""Gera CPF com dígito verificador válido. Não existe na Receita.

  python3 gerar-cpf.py        -> 1 CPF
  python3 gerar-cpf.py 20     -> 20 CPFs
"""
import random
import sys


def um():
    n = [random.randint(0, 9) for _ in range(9)]
    for _ in range(2):
        peso = len(n) + 1
        s = sum(d * (peso - i) for i, d in enumerate(n))
        d = 11 - (s % 11)
        n.append(0 if d >= 10 else d)
    return "%d%d%d.%d%d%d.%d%d%d-%d%d" % tuple(n)


if __name__ == "__main__":
    qtd = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    for _ in range(qtd):
        print(um())
