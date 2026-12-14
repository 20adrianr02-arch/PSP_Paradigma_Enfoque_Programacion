:- encoding(utf8).

% Ejemplo real: el cambio que devuelve una máquina expendedora.
% Heurística voraz: usar siempre la moneda más grande que quepa.

% moneda(Centimos): monedas de euro.
moneda(200).
moneda(100).
moneda(50).
moneda(20).
moneda(10).
moneda(5).
moneda(2).
moneda(1).

% cambio(+Centimos, -Monedas)
cambio(Importe, Monedas) :-
    findall(M, moneda(M), Lista),
    sort(0, @>=, Lista, DeMayorAMenor),
    devolver(Importe, DeMayorAMenor, Monedas).

% devolver(+Pendiente, +Disponibles, -Usadas)
devolver(0, _, []) :- !.
devolver(Pendiente, [M | Otras], [M | Usadas]) :-
    M =< Pendiente, !,                        % cabe: se entrega
    Queda is Pendiente - M,
    devolver(Queda, [M | Otras], Usadas).     % la misma moneda puede repetirse
devolver(Pendiente, [_ | Otras], Usadas) :-   % no cabe: siguiente moneda
    devolver(Pendiente, Otras, Usadas).

demo_cambio :-
    cambio(186, Monedas),
    length(Monedas, Cuantas),
    format("Cambio de 186 céntimos: ~w (~w monedas)~n", [Monedas, Cuantas]).
