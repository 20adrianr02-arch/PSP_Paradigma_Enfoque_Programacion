:- encoding(utf8).

% Método exacto: prueba todas las combinaciones. Sirve para comparar.

% optimo(+Capacidad, -Mochila, -Valor)
optimo(Capacidad, Mochila, Valor) :-
    findall(Nombre, objeto(Nombre, _, _), Todos),
    findall(V-S,
            ( subconjunto(Todos, S), sumar(S, P, V), P =< Capacidad ),
            Soluciones),
    max_member(Valor-Mochila, Soluciones).

% subconjunto(+Lista, -Subconjunto): genera, uno a uno, todos los subconjuntos.
subconjunto([], []).
subconjunto([X | Resto], [X | Sub]) :-    % con X
    subconjunto(Resto, Sub).
subconjunto([_ | Resto], Sub) :-          % sin X
    subconjunto(Resto, Sub).
