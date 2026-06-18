:- consult('k_souvislost.pl').

% cesta(+N, -Graf): cesta P_n (souvislost 1)
cesta(N, Graf) :-
    numlist(1, N, V),
    findall(I-J, ( between(1, N, I), J is I + 1, J =< N ), E),
    vytvor_graf(V, E, Graf).

% kruznice(+N, -Graf): kružnice C_n, N>=3 (souvislost 2)
kruznice(N, Graf) :-
    N >= 3, numlist(1, N, V),
    findall(I-J, ( between(1, N, I), J is I mod N + 1 ), E),
    vytvor_graf(V, E, Graf).

% uplny(+N, -Graf): úplný graf K_n (souvislost N-1)
uplny(N, Graf) :-
    numlist(1, N, V),
    findall(I-J, ( member(I, V), member(J, V), I < J ), E),
    vytvor_graf(V, E, Graf).

% uplny_bipartitni(+M, +N, -Graf): K_{m,n} (souvislost min(M,N))
uplny_bipartitni(M, N, Graf) :-
    numlist(1, M, Leva), M1 is M + 1, MN is M + N, numlist(M1, MN, Prava),
    append(Leva, Prava, V),
    findall(A-B, ( member(A, Leva), member(B, Prava) ), E),
    vytvor_graf(V, E, Graf).

% kolo(+N, -Graf): kolo W_n = C_n + střed 0, N>=3 (souvislost 3)
kolo(N, Graf) :-
    N >= 3, kruznice(N, graf(Vc, Ec)),
    findall(0-I, member(I, Vc), Paprsky),
    append(Ec, Paprsky, E),
    vytvor_graf([0 | Vc], E, Graf).

% mrizka(+R, +C, -Graf): mřížka R x C, vrcholy r(I,J) (souvislost 2 pro R,C >= 2)
mrizka(R, C, Graf) :-
    findall(r(I, J), ( between(1, R, I), between(1, C, J) ), V),
    findall(r(I, J)-r(I2, J), ( between(1, R, I), between(1, C, J), I2 is I + 1, I2 =< R ), Dolu),
    findall(r(I, J)-r(I, J2), ( between(1, R, I), between(1, C, J), J2 is J + 1, J2 =< C ), Vpravo),
    append(Dolu, Vpravo, E),
    vytvor_graf(V, E, Graf).

% vypis_graf(+Graf): stručný výpis, u velkých grafů jen počty
vypis_graf(graf(V, E)) :-
    length(V, N), length(E, M),
    format("  vrcholů: ~w, hran: ~w~n", [N, M]),
    ( M =< 20 -> format("  V = ~w~n  E = ~w~n", [V, E]) ; true ).

% analyzuj(+Jmeno, +Graf): vypíše souvislost a minimální vrcholový řez
analyzuj(Jmeno, Graf) :-
    format("### ~w~n", [Jmeno]),
    vypis_graf(Graf),
    vrcholova_souvislost(Graf, K, Rez),
    format("  vrcholová souvislost = ~w~n", [K]),
    ( Rez == zadny -> format("  minimální vrcholový řez: neexistuje (úplný/triviální graf)~n", [])
    ; Rez == []    -> format("  minimální vrcholový řez: graf je nesouvislý~n", [])
    ;                 format("  minimální vrcholový řez: ~w~n", [Rez])
    ),
    nl.

% demo/0: vypíše souvislost a minimální řez pro několik grafů
demo :-
    cesta(6, P), kruznice(6, C), uplny(5, K5), uplny_bipartitni(3, 4, B),
    kolo(6, W), mrizka(3, 3, M), mrizka(6, 6, M2),
    vytvor_graf([1, 2, 3, 4, 5, 6], [1-2, 2-3, 1-3, 4-5, 5-6, 4-6, 3-4], Most),
    vytvor_graf([a, b, c, d], [a-b, c-d], Nesouvisly),
    Grafy = ['Cesta P6'-P, 'Kružnice C6'-C, 'Úplný graf K5'-K5,
             'Úplný bipartitní K3,4'-B, 'Kolo W6'-W, 'Mřížka 3x3'-M,
             'Dva trojúhelníky (most)'-Most, 'Nesouvislý graf'-Nesouvisly,
             'Velká mřížka 6x6'-M2],
    format("~n=== Vrcholová k-souvislost grafu pomocí maximálního toku ===~n~n", []),
    forall(member(Jmeno-G, Grafy), analyzuj(Jmeno, G)).
