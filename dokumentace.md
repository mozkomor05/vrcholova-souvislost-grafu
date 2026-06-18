# Určení vrcholové k-souvislosti grafu

Zápočtový program z Neprocedurálního programování (NPRG005) v jazyce Prolog.

Zadání: _k-souvislost grafu, určení vrcholové souvislosti grafu jako
aplikace algoritmu pro nalezení maximálního toku v síti._

Program pro neorientovaný graf spočítá vrcholovou souvislost, tedy největší
$k$, pro které je graf $k$-vrcholově souvislý. Umí také ověřit $k$-souvislost
pro dané $k$ a najít minimální vrcholový řez.

## Spuštění

```
swipl priklady.pl
?- demo.
```

Dávkově `swipl -g demo -t halt priklady.pl`. Vlastní dotaz:

```prolog
?- kruznice(6, G), vrcholova_souvislost(G, K, Rez).
K = 2, Rez = [2, 6].
```

Generátory grafů `cesta/2`, `kruznice/2`, `uplny/2`, `uplny_bipartitni/3`,
`kolo/2` a `mrizka/3` spolu s predikátem `demo/0` jsou v `priklady.pl`, vlastní
implementace v `k_souvislost.pl`. Soubor `priklady.pl` načítá implementaci
relativní cestou, proto je potřeba `swipl` spouštět z adresáře programu.

## Reprezentace

Graf je term `graf(Vrcholy, Hrany)`. `Vrcholy` je setříděný seznam vrcholů,
kterými mohou být atomy, čísla i složené termy, například `r(1,2)`. `Hrany` je
setříděný seznam neorientovaných hran `A-B`, kde $A \prec B$. Graf staví
`vytvor_graf/3`, který setřídí vrcholy, sjednotí orientaci hran a odstraní
duplicity, smyčky a hrany s koncem mimo množinu vrcholů.

Tokovou síť tvoří asociativní pole `assoc`, vyvážený strom z uzlu na seznam
dvojic `soused-kapacita`, kde kapacita je zbývající kapacita oblouku
v reziduální síti. Nalezení uzlu v poli stojí $O(\log n)$, samotný oblouk se
pak v jeho seznamu sousedů najde lineárně.

## Algoritmus

### Lokální souvislost přes maximální tok

Lokální souvislost nesousedních vrcholů $U$ a $W$ je maximální počet vnitřně
vrcholově disjunktních cest z $U$ do $W$. Podle Mengerovy věty se rovná
velikosti nejmenšího vrcholového řezu, který $U$ a $W$ oddělí.

`lokalni_souvislost/4` ji počítá jako maximální tok v síti, kterou staví
`postav_sit/2`:

- vrchol $v$ se rozdělí na uzly `in(v)` a `out(v)` spojené obloukem
  `in(v) -> out(v)` s kapacitou $1$, takže vrchol unese nejvýše jednu cestu,
- hranu $\{a, b\}$ nahradí oblouky `out(a) -> in(b)` a `out(b) -> in(a)`
  s kapacitou $N + 1$, kterou tok nikdy nevyčerpá, neboť celkový tok nepřekročí
  počet vrcholů,
- zdroj je `out(U)`, spotřebič `in(W)`.

Jednotkové kapacity vrcholů rozloží tok na vrcholově disjunktní cesty, takže
maximální tok je přesně lokální souvislost. Vysoké kapacity hran zaručí, že
nejmenší řez sítě vede jen přes vrcholové oblouky, a odpovídá tak vrcholovému
řezu grafu.

### Maximální tok

Tok počítá `max_tok/5` Ford-Fulkersonovou metodou. Dokud v síti existuje
zlepšující cesta, pošle po ní tok rovný kapacitě cesty, tedy nejmenší zbývající
kapacitě podél ní. O to se starají `kapacita_cesty/3` a `posli/4`. Ke každému
oblouku síť drží i reverzní oblouk s počáteční kapacitou $0$, kterým jde tok
vracet.

Zlepšující cestu hledá `zlepsujici_cesta/4`. Predikát `dosazitelne/3` projde
síť do šířky po obloucích s kladnou kapacitou a každému dosaženému uzlu
zapamatuje předchůdce. Každý uzel přidá nejvýše jednou, takže prohledání je
polynomiální a jde o variantu Edmonds-Karpova algoritmu. Dosáhne-li spotřebič,
`zpetna_cesta/4` z předchůdců poskládá cestu od zdroje.

### Souvislost celého grafu

Vrcholová souvislost grafu je minimum lokálních souvislostí přes nesousední
dvojice. `vrcholova_souvislost/3` toto minimum najde a ošetří zvláštní případy:

- graf s nejvýše jedním vrcholem má souvislost $0$,
- úplný graf nemá nesousední dvojici, jeho souvislost je $N - 1$,
- v nesouvislém grafu má dvojice z různých komponent tok $0$, a souvislost je
  tedy $0$.

Jako zdroj nestačí jediný vrchol, zároveň ale není nutné procházet všechny.
Nejmenší řez má nejvýše $\delta$ vrcholů, kde $\delta$ je nejmenší stupeň, který
určí `min_stupen/3`. Mezi libovolnými $\delta + 1$ vrcholy proto leží aspoň
jeden mimo nejmenší řez, a ten je řezem oddělen od druhé strany. Stačí tedy
volit zdroj z prvních $\delta + 1$ vrcholů a druhý vrchol libovolný. Počet toků
klesne z $O(n^2)$ na $O(\delta n)$.

### Minimální vrcholový řez

Řez vrací `vrcholova_souvislost/3` spolu se souvislostí. Pro nejslabší dvojici
zavolá `vrcholovy_rez/4`, který nasytí síť a `rez_ze_site/4` z ní řez vybere.
Stejné prohledání `dosazitelne/3` najde uzly dosažitelné ze zdroje v nasycené
síti. Vrchol $X$ je v řezu, právě když je dosažitelný jeho `in(X)`, ale ne
`out(X)`. Po odebrání řezu se graf rozpadne.

## Hlavní predikáty

| Predikát                                         | Význam                                                                           |
| ------------------------------------------------ | -------------------------------------------------------------------------------- |
| `vrcholova_souvislost(+Graf, -K, -Rez)`          | souvislost a nejmenší řez, `zadny` u úplného či triviálního, `[]` u nesouvislého |
| `je_k_souvisly(+Graf, +K)`                       | je graf $k$-vrcholově souvislý?                                                  |
| `lokalni_souvislost(+Graf, +U, +W, -K)`          | lokální souvislost nesousedních $U$, $W$                                         |
| `vrcholovy_rez(+Graf, +U, +W, -Rez)`             | nejmenší řez oddělující $U$ a $W$                                                |
| `max_tok(+Sit, +Zdroj, +Spotr, -Hodnota, -Sit2)` | maximální tok v síti                                                             |
| `vytvor_graf(+Vrcholy, +Hrany, -Graf)`           | sestrojí graf                                                                    |

## Testovací data

Testovací data jsou příklady v `priklady.pl`. Generátory vyrobí typické grafy
a `demo/0` pro každý vypíše souvislost a minimální vrcholový řez. Pokryté
případy:

- rodiny se známou souvislostí: cesta ($1$), kružnice ($2$), úplný graf $K_n$
  ($n - 1$), úplný bipartitní $K_{m,n}$ ($\min(m, n)$), kolo ($3$), mřížka ($2$),
- hraniční případy: most mezi dvěma trojúhelníky ($1$) a nesouvislý graf ($0$),
- větší vstup: mřížka $6 \times 6$ ($36$ vrcholů, $60$ hran, souvislost $2$).

## Složitost

Rozštěpená síť má $2n$ uzlů a $O(n + m)$ oblouků včetně reverzních. Jedno
prohledání do šířky navštíví každý oblouk nejvýše jednou a u každého provede
$O(\log n)$ práce s polem, dohromady $O\big((n + m)\log n\big)$. Hodnota toku je
nejvýše $n - 1$, jeden tok proto stojí $O\big(n (n + m)\log n\big)$.

Toků se počítá $O(\delta n)$. Celý výpočet je tak

$$O\big(\delta\, n^2\, (n + m)\log n\big).$$
