:- encoding(utf8).

% Punto de entrada del programa (nivel más alto).
% Carga el resto de archivos y muestra la comparación.

:- ensure_loaded('datos/objetos').
:- ensure_loaded('comun/utilidades').
:- ensure_loaded('heuristica/voraz').
:- ensure_loaded('optimo/fuerza_bruta').
:- ensure_loaded('ejemplo_real/cambio').

% demo/0: compara ambos métodos con la capacidad definida en los datos.
demo :-
    capacidad(Capacidad),
    comparar(Capacidad).

% comparar(+Capacidad): resuelve el problema de las dos formas.
comparar(Capacidad) :-
    voraz(Capacidad, Mochila1, Valor1),
    optimo(Capacidad, Mochila2, Valor2),
    format("Capacidad de la mochila: ~w~n", [Capacidad]),
    format("Heurística voraz: ~w, valor ~w~n", [Mochila1, Valor1]),
    format("Solución óptima:  ~w, valor ~w~n", [Mochila2, Valor2]),
    mostrar_calidad(Valor1, Valor2).

% mostrar_calidad(+ValorVoraz, +ValorOptimo)
mostrar_calidad(_, 0) :- !,
    format("No cabe ningún objeto.~n").
mostrar_calidad(Valor1, Valor2) :-
    Porcentaje is Valor1 * 100 / Valor2,
    format("La heurística alcanza el ~1f% del óptimo.~n", [Porcentaje]).
