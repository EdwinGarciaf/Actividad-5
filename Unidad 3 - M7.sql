drop table bricks cascade constraints;
create table bricks (
  colour varchar2(10),
  shape  varchar2(10),
  weight integer
);

insert into bricks values ( 'red', 'cube', 1 );
insert into bricks values ( 'red', 'pyramid', 2 );
insert into bricks values ( 'red', 'cuboid', 1 );

insert into bricks values ( 'blue', 'cube', 1 );
insert into bricks values ( 'blue', 'pyramid', 2 );

insert into bricks values ( 'green', 'cube', 3 );

commit;

/* Funciones Agregadas */

/* Por ejemplo, count() devuelve el número de filas procesadas por la consulta. */

select count (*) from bricks;

/* Esto devuelve el número de filas no nulas para la expresión. */

select count ( colour ) from bricks;

/* Algunas otras funciones son:

    Sum: the result of adding up all the values for the expression in the group
    Min: the smallest value in the group
    Max: the largest value in the group
    Avg: the arithmetic mean of all the values in the group
    Stddev: the standard deviation
    Median: the middle value in the data set
    Variance: the statistical variance of the values
    Stats_mode: the most common value in the group
    sqrt: raíz cuadrada */

select sum ( weight ), min ( weight ), max ( weight ),
       avg ( weight ), stddev ( weight ),
       median ( weight ), variance ( weight ),
       stats_mode ( weight ),
       sqrt (variance ( weight ))
from   bricks;

/* Distinto vs Todo */

select * from BRICKS;

/* Puedes encontrar la cantidad de valores diferentes en la columna de color pasando "color distinto" a count. */

select count ( distinct colour ) number_of_different_colours
from   bricks;

/* Puedes indicarle explícitamente a la función que procese cada fila con la palabra clave all. */

select count ( all colour ) total_number_of_rows,
       count ( distinct colour ) number_of_different_colours,
       count ( unique colour ) number_of_unique_colours
from   bricks;

/* También se puede usar distinct en la mayoría de las funciones estadísticas, como suma y promedio */

select sum ( weight ) total_weight, 
       sum ( distinct weight ) sum_of_unique_weights,
       avg ( weight ) overall_mean, 
       avg ( distinct weight ) mean_of_unique_weights
from   bricks;

/* Ejercicio 4 - Try it! */

select count(distinct shape) number_of_shapes,
       stddev(distinct weight) distinct_weight_stddev
from   bricks;

/* Agrupacion de agregados */

/* Por ejemplo, lo siguiente devuelve el número de filas para cada color: */

select colour, count (*)
from   bricks
group  by colour;

/* No es necesario incluir todas las columnas del grupo en la cláusula SELECT. */

select count (*)
from   bricks
group  by colour;

/* lo siguiente generará una excepción porque la forma está en la selección, pero no en el 'Group by' */

select colour, shape, count (*)
from   bricks
group  by colour;

/* Ejercicio 6 - Try it! */
/* Complete la siguiente consulta para devolver el peso total de cada forma almacenada en la tabla de ladrillos */

select shape, 
       sum(weight) as shape_weight
from   bricks
group by shape;

/* Filtrado de agregados */

/* La base de datos procesa la agrupación después de la cláusula where. */

select colour, count (*)
from   bricks
where  weight > 1
group  by colour;

/* Cuando solo se necesitan sin 'Null' */

select colour, count (*)
from   bricks
where  weight > 1 and not colour is null
group  by colour;

/* Solo se pueden filtrar valores no agregados en la cláusula where. Si se incluyen funciones de agregación, se generará un error.
Por ejemplo, lo siguiente intenta devolver los colores que tienen más de una fila */

select colour, count ()
from   bricks
where  count (*) > 1
group  by colour;

/* arroja un error ORA-00934.
Para filtrar funciones de agregación, use la cláusula "having". */

select colour, count (*)
from   bricks
group  by colour
having count (*) > 1;

select colour, count (*)
from   bricks
having count (*) > 1 
group  by colour;

/* Puedes usar diferentes funciones en tus cláusulas select y having. */

select colour, count (*)
from   bricks
having sum ( weight ) > 1
group  by colour;

/* Quitando 'Null' */

select colour, count (*)
from   bricks
where not colour is null
having sum ( weight ) > 1
group  by colour;

/* Ordenar tabla por color */

select colour, count (*)
from   bricks
where not colour is null
having sum ( weight ) > 1
group  by colour
order by colour desc;

/*  asc: Ascendente
    desc: Descendente */


/* Ejercicio 8 - Try it! */

select shape, 
       sum(weight) AS shape_weight
from   bricks
group by shape
having sum(weight) < 4;

/* 9. Generando Subtotales */

/* Rollup */

/* La acumulación genera los subtotales de las columnas que la componen, de derecha a izquierda. */

rollup ( colour, shape )

/* Los grupos que utilizan cada columna del resumen son filas regulares. Los que se basan en un subconjunto son filas superagregadas. */

select colour, shape, count (*)
from   bricks
where not colour is null
group  by rollup ( colour, shape );

/* Puede combinar un rollup con columnas no rollup. 8 */

select colour, shape, count (*)
from   bricks
group  by colour, rollup ( shape );

/* El rollup calcula N+1 agrupaciones, donde N es el número de expresiones en el rollup. */

/* Cubo */

/* Cube calcula los subtotales de cada combinación de columnas. */

cube ( colour, shape )

/* Se obtienen agrupaciones para:

    Cada par (color, forma)
    Cada color
    Cada forma
    Todas las filas de la tabla */

select colour, shape, count (*)
from   bricks
where not colour is Null
group  by cube ( colour, shape );