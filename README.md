# Programación lógica y algoritmos heurísticos

Actividad sobre paradigmas de programación.

- **Paradigma elegido:** programación lógica (Prolog).
- **Enfoque elegido:** algoritmos heurísticos.
- **Problema de ejemplo:** el problema de la mochila.

La documentación va de lo más general a lo más concreto, empezando por la teoría y terminando en el código.

## Índice

1. [La programación lógica](#1-la-programación-lógica)
2. [Los algoritmos heurísticos](#2-los-algoritmos-heurísticos)
3. [El problema de la mochila](#3-el-problema-de-la-mochila)
4. [Estructura de la actividad](#4-estructura-de-la-actividad)
5. [El código, de arriba abajo](#5-el-código-de-arriba-abajo)
6. [Cómo lo ejecuta Prolog por dentro](#6-cómo-lo-ejecuta-prolog-por-dentro)
7. [Un ejemplo real: la máquina expendedora](#7-un-ejemplo-real-la-máquina-expendedora)

## 1. La programación lógica

Un programa en Prolog es una **base de conocimiento** formada por tres cosas:

**Hechos**, que son verdades sin condiciones:

```prolog
objeto(a, 6, 30).      % existe un objeto a, de peso 6 y valor 30
```

**Reglas**, que son verdades con condiciones. El símbolo `:-` se lee "si" y la coma se lee "y":

```prolog
cabe(Nombre, Libre) :- objeto(Nombre, Peso, _), Peso =< Libre.
```

**Consultas**, que son preguntas al programa:

```prolog
?- objeto(a, Peso, Valor).
% Peso = 6, Valor = 30
```

Las palabras que empiezan por mayúscula (`Peso`) son **variables**; las que empiezan por minúscula (`a`) son **constantes**.

## 2. Los algoritmos heurísticos

Una **heurística** es una regla práctica que encuentra una solución **aproximada** en un tiempo razonable. No garantiza que sea la mejor.

Se usan cuando revisar todas las posibilidades es demasiado lento.

En esta actividad se usa una heurística **voraz** (*greedy*): en cada paso se elige la opción que parece mejor en ese momento y no se vuelve atrás.

## 3. El problema de la mochila

Hay una mochila que aguanta un peso máximo y varios objetos, cada uno con un peso y un valor. Cada objeto se coge entero o no se coge. Se busca el **mayor valor posible** sin pasarse de peso.

Con capacidad **10**:

| Objeto | Peso | Valor | Valor / peso |
|---|---|---|---|
| a | 6 | 30 | 5 |
| b | 5 | 20 | 4 |
| c | 5 | 20 | 4 |

La regla voraz es: **coger primero el objeto con mejor relación valor/peso**.

## 4. Estructura de la actividad

```text
.
├── README.md
└── src
    ├── main.pl                 punto de entrada
    ├── heuristica
    │   └── voraz.pl            solución aproximada
    ├── optimo
    │   └── fuerza_bruta.pl     solución exacta, para comparar
    ├── ejemplo_real
    │   └── cambio.pl           cambio de una máquina expendedora
    ├── comun
    │   └── utilidades.pl       reglas compartidas
    └── datos
        └── objetos.pl          hechos del problema
```

## 5. El código, de arriba abajo

### Nivel 1: el programa principal (`src/main.pl`)

Primero carga los demás archivos con `ensure_loaded`. Después define la regla `demo`:

```prolog
demo :-
    capacidad(Capacidad),
    comparar(Capacidad).
```

Se lee: "para hacer la demo, mira cuál es la capacidad y compara con ella".

`comparar` resuelve el problema de las dos formas, escribe los resultados y calcula qué porcentaje del óptimo ha logrado la heurística:

```prolog
comparar(Capacidad) :-
    voraz(Capacidad, Mochila1, Valor1),
    optimo(Capacidad, Mochila2, Valor2),
    ...
```

### Nivel 2: las dos estrategias

#### Heurística voraz (`src/heuristica/voraz.pl`)

```prolog
voraz(Capacidad, Mochila, Valor) :-
    ordenar_por_ratio(Ordenados),
    llenar(Ordenados, Capacidad, Mochila),
    sumar(Mochila, _, Valor).
```

Son tres pasos: ordenar, llenar y sumar. El guion bajo `_` indica que ese dato (el peso total) no interesa.

#### Solución óptima (`src/optimo/fuerza_bruta.pl`)

```prolog
optimo(Capacidad, Mochila, Valor) :-
    findall(Nombre, objeto(Nombre, _, _), Todos),
    findall(V-S,
            ( subconjunto(Todos, S), sumar(S, P, V), P =< Capacidad ),
            Soluciones),
    max_member(Valor-Mochila, Soluciones).
```

1. Reúne los nombres de todos los objetos.
2. Genera todas las combinaciones y se queda con las que caben.
3. Elige la de mayor valor. Si hay un empate, devuelve una sola de ellas.

### Nivel 3: las reglas auxiliares

#### `ordenar_por_ratio`

```prolog
ordenar_por_ratio(Ordenados) :-
    findall(obj(Ratio, Nombre, Peso),
            ( objeto(Nombre, Peso, Valor), Ratio is Valor / Peso ),
            Lista),
    sort(1, @>=, Lista, Ordenados).
```

- `findall` recoge en una lista todas las soluciones de una consulta.
- `is` calcula una operación aritmética.
- `sort(1, @>=, ...)` ordena por el primer dato (el ratio), de mayor a menor, sin eliminar empates.

#### `llenar`

Recorre la lista ordenada. Tiene tres casos:

```prolog
llenar([], _, []).                                  % 1. no quedan objetos
llenar([obj(_, Nombre, Peso) | Resto], Libre, [Nombre | Mochila]) :-
    Peso =< Libre, !,                               % 2. cabe: se coge
    Queda is Libre - Peso,
    llenar(Resto, Queda, Mochila).
llenar([_ | Resto], Libre, Mochila) :-              % 3. no cabe: se salta
    llenar(Resto, Libre, Mochila).
```

- `[X | Resto]` separa una lista en su primer elemento y los demás.
- La regla se llama a sí misma: es **recursividad**, la forma de repetir en Prolog.
- El `!` (**corte**) impide volver atrás: si el objeto cabe, la decisión es definitiva. Es lo que hace que el algoritmo sea voraz.

#### `subconjunto`

Para cada objeto hay dos opciones, meterlo o no meterlo:

```prolog
subconjunto([], []).
subconjunto([X | Resto], [X | Sub]) :- subconjunto(Resto, Sub).   % con X
subconjunto([_ | Resto], Sub)       :- subconjunto(Resto, Sub).   % sin X
```

#### `sumar` (`src/comun/utilidades.pl`)

Suma el peso y el valor de una lista de objetos, uno a uno, también con recursividad.

### Nivel 4: los hechos (`src/datos/objetos.pl`)

Es la base de todo. Para probar otro caso basta con cambiar estos datos:

```prolog
capacidad(10).

objeto(a, 6, 30).
objeto(b, 5, 20).
objeto(c, 5, 20).
```

## 6. Cómo lo ejecuta Prolog por dentro

Prolog responde a una consulta usando dos mecanismos:

- **Unificación:** hace coincidir la pregunta con un hecho o una regla y da valor a las variables.
- **Vuelta atrás** (*backtracking*): si un camino falla, o se piden más soluciones, regresa y prueba otro. Así `subconjunto` genera todas las combinaciones.

### Traza de la heurística con capacidad 10

| Paso | Objeto | ¿Cabe? | Peso libre después | Mochila |
|---|---|---|---|---|
| 1 | a (peso 6) | Sí, 6 ≤ 10 | 4 | [a] |
| 2 | b (peso 5) | No, 5 > 4 | 4 | [a] |
| 3 | c (peso 5) | No, 5 > 4 | 4 | [a] |

Resultado: `[a]`, con valor **30**.

La fuerza bruta encuentra `[b, c]`, que pesa 10 y vale **40**. La heurística se equivoca porque coge `a` al principio y ya no puede rectificar.

## 7. Un ejemplo real: la máquina expendedora

Cuando compramos en una máquina expendedora y sobra dinero, hay que devolver el cambio con pocas monedas. La forma habitual es la misma que usa mucha gente al dar el cambio en una tienda: **empezar por la moneda más grande que quepa** y repetir. Es una heurística voraz.

El código está en `src/ejemplo_real/cambio.pl`:

```prolog
devolver(0, _, []) :- !.                      % no queda nada por devolver
devolver(Pendiente, [M | Otras], [M | Usadas]) :-
    M =< Pendiente, !,                        % cabe: se entrega
    Queda is Pendiente - M,
    devolver(Queda, [M | Otras], Usadas).
devolver(Pendiente, [_ | Otras], Usadas) :-   % no cabe: siguiente moneda
    devolver(Pendiente, Otras, Usadas).
```

Para devolver 1,86 € (186 céntimos):

```prolog
?- demo_cambio.
% Cambio de 186 céntimos: [100,50,20,10,5,1] (6 monedas)
```

Con las monedas de euro, y habiendo monedas suficientes, este método da el menor número de monedas. Con otras monedas puede fallar. Si existieran monedas de 4, 3 y 1, para devolver 6:

```prolog
?- devolver(6, [4, 3, 1], Monedas).
% Monedas = [4,1,1]     (3 monedas, cuando bastaba con [3,3])
```

Otro ejemplo conocido es el **antivirus**: muchos incluyen un "análisis heurístico", que señala archivos sospechosos por su comportamiento o sus características aunque no estén en la lista de virus conocidos. Puede equivocarse, pero detecta amenazas nuevas.

