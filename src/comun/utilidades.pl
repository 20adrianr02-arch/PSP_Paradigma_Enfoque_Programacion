:- encoding(utf8).

% Reglas que usan los dos métodos.

% sumar(+Nombres, -PesoTotal, -ValorTotal)
sumar([], 0, 0).
sumar([Nombre | Resto], Peso, Valor) :-
    objeto(Nombre, P1, V1),
    sumar(Resto, P2, V2),
    Peso is P1 + P2,
    Valor is V1 + V2.
