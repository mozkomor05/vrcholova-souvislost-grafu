% vytvor_graf(+Vrcholy, +Hrany, -Graf)
vytvor_graf(Vrcholy0, Hrany0, graf(Vrcholy, Hrany)) :-
    sort(Vrcholy0, Vrcholy),
    maplist(normalizuj_hranu, Hrany0, Hrany1),
    sort(Hrany1, Hrany2),
    include(platna_hrana(Vrcholy), Hrany2, Hrany).

% normalizuj_hranu(+A-B, -X-Y)
normalizuj_hranu(A-B, X-Y) :- ( A @< B -> X = A, Y = B ; X = B, Y = A ).

% platna_hrana(+Vrcholy, +Hrana)
platna_hrana(Vrcholy, A-B) :- A \== B, memberchk(A, Vrcholy), memberchk(B, Vrcholy).

% je_uplny(+Graf)
je_uplny(graf(V, E)) :- length(V, N), length(E, M), M =:= N * (N - 1) // 2.

% postav_sit(+Graf, -Sit): rozštěpená síť jako assoc uzel -> [soused-kapacita]
postav_sit(graf(V, E), Sit) :-
    length(V, N), Inf is N + 1,
    findall(in(X)-(out(X)-1), member(X, V), VrcholoveOblouky),
    findall(out(A)-(in(B)-Inf),
            ( member(X-Y, E), ( A = X, B = Y ; A = Y, B = X ) ),
            HranoveOblouky),
    append(VrcholoveOblouky, HranoveOblouky, Dopredne),
    findall(T-(F-0), member(F-(T-_), Dopredne), Zpetne),
    append(Dopredne, Zpetne, Oblouky),
    keysort(Oblouky, Serazene),
    group_pairs_by_key(Serazene, Skupiny),
    list_to_assoc(Skupiny, Sit).

% max_tok(+Sit, +Zdroj, +Spotr, -Hodnota, -Sit2)
max_tok(Sit, Z, S, Hodnota, Sit2) :-
    ( zlepsujici_cesta(Sit, Z, S, Cesta)
    -> kapacita_cesty(Cesta, Sit, Delta),
       posli(Cesta, Delta, Sit, Sit1),
       max_tok(Sit1, Z, S, H, Sit2),
       Hodnota is H + Delta
    ;  Hodnota = 0, Sit2 = Sit
    ).

% zlepsujici_cesta(+Sit, +Z, +S, -Cesta)
zlepsujici_cesta(Sit, Z, S, Cesta) :-
    dosazitelne(Sit, Z, Predch),
    get_assoc(S, Predch, _),
    zpetna_cesta(S, Z, Predch, Cesta).

% zpetna_cesta(+Uzel, +Zdroj, +Predch, -Cesta)
zpetna_cesta(Z, Z, _, [Z]) :- !.
zpetna_cesta(U, Z, Predch, Cesta) :-
    get_assoc(U, Predch, P),
    zpetna_cesta(P, Z, Predch, Zacatek),
    append(Zacatek, [U], Cesta).

% dosazitelne(+Sit, +Zdroj, -Predch): assoc předchůdců dosažitelných uzlů (BFS)
dosazitelne(Sit, Zdroj, Predch) :-
    list_to_assoc([Zdroj-Zdroj], Predch0),
    bfs(Sit, [Zdroj], Predch0, Predch).

% bfs(+Sit, +Fronta, +Predch0, -Predch)
bfs(_, [], Predch, Predch).
bfs(Sit, [U | Fronta], Predch0, Predch) :-
    get_assoc(U, Sit, Sousede),
    findall(V, ( member(V-C, Sousede), C > 0, \+ get_assoc(V, Predch0, _) ), Nove),
    foldl(zaznam(U), Nove, Predch0, Predch1),
    append(Fronta, Nove, Fronta1),
    bfs(Sit, Fronta1, Predch1, Predch).

% zaznam(+Predchudce, +Uzel, +Predch0, -Predch)
zaznam(P, U, Predch0, Predch) :- put_assoc(U, Predch0, P, Predch).

% kapacita_cesty(+Cesta, +Sit, -Delta): nejmenší zbývající kapacita podél cesty
kapacita_cesty([U, V], Sit, C) :- !, get_assoc(U, Sit, Vs), memberchk(V-C, Vs).
kapacita_cesty([U, V | R], Sit, Delta) :-
    get_assoc(U, Sit, Vs), memberchk(V-C, Vs),
    kapacita_cesty([V | R], Sit, D), Delta is min(C, D).

% posli(+Cesta, +Delta, +Sit, -Sit2)
posli([_], _, Sit, Sit) :- !.
posli([U, V | R], Delta, Sit, Sit2) :-
    pricti(U, V, -Delta, Sit, Sit1),
    pricti(V, U, Delta, Sit1, Sit3),
    posli([V | R], Delta, Sit3, Sit2).

% pricti(+U, +V, +D, +Sit, -Sit2): změní kapacitu oblouku U->V o D
pricti(U, V, D, Sit, Sit2) :-
    get_assoc(U, Sit, Vs),
    selectchk(V-C, Vs, V-C2, Vs2), C2 is C + D,
    put_assoc(U, Sit, Vs2, Sit2).

% lokalni_souvislost(+Graf, +U, +W, -K)
lokalni_souvislost(Graf, U, W, K) :-
    postav_sit(Graf, Sit),
    max_tok(Sit, out(U), in(W), K, _).

% vrcholovy_rez(+Graf, +U, +W, -Rez)
vrcholovy_rez(Graf, U, W, Rez) :-
    Graf = graf(V, _),
    postav_sit(Graf, Sit),
    max_tok(Sit, out(U), in(W), _, Sit2),
    rez_ze_site(V, Sit2, out(U), Rez).

% rez_ze_site(+V, +Sit, +Zdroj, -Rez)
rez_ze_site(V, Sit, Zdroj, Rez) :-
    dosazitelne(Sit, Zdroj, Predch),
    findall(X, ( member(X, V), get_assoc(in(X), Predch, _), \+ get_assoc(out(X), Predch, _) ), Rez).

% sousedi(+A, +B, +E): A a B spojuje hrana
sousedi(A, B, E) :- normalizuj_hranu(A-B, H), memberchk(H, E).

% min_stupen(+V, +E, -D): nejmenší stupeň vrcholu
min_stupen(V, E, D) :-
    aggregate_all(min(S),
                  ( member(X, V), aggregate_all(count, ( member(A-B, E), ( A == X ; B == X ) ), S) ),
                  D).

% vrcholova_souvislost(+Graf, -K, -Rez): minimum lokálních souvislostí
vrcholova_souvislost(graf(V, E), K, Rez) :-
    length(V, N),
    ( N =< 1
    -> K = 0, Rez = zadny
    ; je_uplny(graf(V, E))
    -> K is N - 1, Rez = zadny
    ; min_stupen(V, E, D), D1 is D + 1, length(Zdroje, D1), append(Zdroje, _, V),
      setof(Kuw-(A-B),
            ( member(A, Zdroje), member(B, V), A \== B, \+ sousedi(A, B, E),
              lokalni_souvislost(graf(V, E), A, B, Kuw) ),
            [K-(U-W) | _]),
      vrcholovy_rez(graf(V, E), U, W, Rez)
    ).

% je_k_souvisly(+Graf, +K)
je_k_souvisly(graf(V, E), K) :-
    length(V, N), N > K,
    vrcholova_souvislost(graf(V, E), Souvislost, _), Souvislost >= K.
