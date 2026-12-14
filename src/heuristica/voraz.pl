:- encoding(utf8).

% Heurística voraz: coge primero los objetos con mejor relación valor/peso.

% voraz(+Capacidad, -Mochila, -Valor)
voraz(Capacidad, Mochila, Valor) :-
    ordenar_por_ratio(Ordenados),
    llenar(Ordenados, Capacidad, Mochila),
    sumar(Mochila, _, Valor).

% ordenar_por_ratio(-Ordenados): de mayor a menor valor/peso.
ordenar_por_ratio(Ordenados) :-
    findall(obj(Ratio, Nombre, Peso),
            ( objeto(Nombre, Peso, Valor), Ratio is Valor / Peso ),
            Lista),
    sort(1, @>=, Lista, Ordenados).

% llenar(+Ordenados, +Libre, -Mochila)
llenar([], _, []).
llenar([obj(_, Nombre, Peso) | Resto], Libre, [Nombre | Mochila]) :-
    Peso =< Libre, !,                     % si cabe, se coge
    Queda is Libre - Peso,
    llenar(Resto, Queda, Mochila).
llenar([_ | Resto], Libre, Mochila) :-    % si no cabe, se salta
    llenar(Resto, Libre, Mochila).
