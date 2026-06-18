# Vrcholová k-souvislost grafu

Zápočtový program z Neprocedurálního programování (NPRG005), Prolog.
Určuje vrcholovou souvislost neorientovaného grafu pomocí maximálního toku
v síti. Reprezentace, algoritmus a složitost jsou v [`dokumentace.md`](dokumentace.md).

## Soubory

| Soubor            | Co obsahuje                                           |
| ----------------- | ----------------------------------------------------- |
| `k_souvislost.pl` | implementace (graf, maximální tok, souvislost a řez)  |
| `priklady.pl`     | generátory grafů a `demo/0`, načítá `k_souvislost.pl` |
| `dokumentace.md`  | popis reprezentace, algoritmu a predikátů             |

## Spuštění

```
swipl priklady.pl
?- demo.
```

Dávkově `swipl -g demo -t halt priklady.pl`.

## Vlastní dotazy

```prolog
?- kruznice(6, G), vrcholova_souvislost(G, K, Rez).  % K = 2, Rez = [2,6]
?- uplny(5, G), je_k_souvisly(G, 4).                 % true
?- kolo(6, G), vrcholova_souvislost(G, K, Rez).      % K = 3, Rez = [0,2,6]
?- vytvor_graf([a,b,c,d], [a-b,b-c,c-d,d-a,a-c], G),
   vrcholova_souvislost(G, K, Rez).
```

Generátory grafů: `cesta/2`, `kruznice/2`, `uplny/2`, `uplny_bipartitni/3`,
`kolo/2`, `mrizka/3`. Očekávané hodnoty souvislosti popisuje
[`dokumentace.md`](dokumentace.md).
