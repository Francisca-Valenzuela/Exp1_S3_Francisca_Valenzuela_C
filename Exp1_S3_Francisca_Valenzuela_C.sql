 
  
-- Caso 1: Listado de Clientes con Rango de Renta

/* Objetivo: Generar un listado detallado de clientes que posean teléfono celular, 
clasificados por tramos de renta dentro de un rango específico definido 
por el usuario 

TRAMOS: TRAMO 1 (>$50000), TRAMO 2 ($400000-$500000), TRAMO 4 ($200000-$399999), TRAMO 4 (<$20000)
PARAMETROS: &RENTA_MINIMA Y &RENTA_MAXIMA para definir rango de consulta

*/


SELECT
    TO_CHAR(numrut_cli, '99G999G999') || '-' || dvrut_cli AS "RUT Cliente",
    INITCAP(nombre_cli || ' ' || appaterno_cli || ' ' || apmaterno_cli) AS "Nombre Completo Cliente",
    INITCAP(direccion_cli) AS "Dirección Cliente",
    TO_CHAR(renta_cli, '$99G999G999') AS "Renta Cliente",
    SUBSTR(LPAD(celular_cli, 9, '0'), 1, 2) || '-' || 
    SUBSTR(LPAD(celular_cli, 9, '0'), 3, 3) || '-' || 
    SUBSTR(LPAD(celular_cli, 9, '0'), 6) AS "Celular Cliente",
    (CASE 
        WHEN renta_cli > 500000 THEN 'TRAMO 1'
        WHEN renta_cli BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN renta_cli BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        WHEN renta_cli < 200000 THEN 'TRAMO 4'
        ELSE 'SIN TRAMO'
    END) AS "Tramo Renta Cliente"
FROM 
    cliente
WHERE 
    celular_cli IS NOT NULL
    AND renta_cli BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
ORDER BY 
    "Nombre Completo Cliente" ASC;


-- Caso 2: Reporte de sueldo promedio por categoría de empleado y sucursal.
/*
Objetivo: Generar un informe que muestre el sueldo promedio de empleados agrupados por categoría y sucursal, permitiendo
filtrar por un sueldo promedio mínimo
*/

SELECT
    id_categoria_emp AS "CODIGO_CATEGORIA",
    DECODE (id_categoria_emp,
    1, 'Gerente',
    2, 'Supervisor',
    3, 'Ejecutivo de Arriendo',
    4, 'Auxiliar',
    'CATEGORIA DESCONOCIDA'
    ) AS "DESCRIPCION_CATEGORIA",
    COUNT(numrut_emp) AS "CANTIDAD_EMPLEADOS",   
    
    (CASE 
    WHEN id_sucursal = 10  THEN 'Sucursal Las Condes'
    WHEN id_sucursal = 20 THEN 'Sucursal Santiago Centro'
    WHEN id_sucursal = 30 THEN 'Sucursal Providencia'
    WHEN id_sucursal = 40 THEN 'Sucursal Vitacura'
    ELSE 'SUCURSAL DESCONOCIDA'
    END) AS "SUCURSAL",
    
    TO_CHAR(ROUND(AVG(sueldo_emp)),'L999G999G999') AS "SUELDO PROMEDIO"
FROM 
    empleado
GROUP BY
    id_categoria_emp,
    id_sucursal
HAVING
    AVG(sueldo_emp) >&SUELDO_PROMEDIO_MINIMO
ORDER BY
    AVG(sueldo_emp) DESC;
    


-- CASO 3: Arriendo Promedio por Tipo de Propiedad
/*
Genera un informe analítico de propiedades agrupadas por tipo,
calculando métricas clave de rentabilidad y superficie para la toma de decisiones
comerciales de ASOCIADOS Corredora de Propiedades.
*/


SELECT
id_tipo_propiedad AS "CODIGO_TIPO",
DECODE
(id_tipo_propiedad,
'A', 'CASA',
'B', 'DEPARTAMENTO',
'C', 'LOCAL',
'D', 'PARCELA SIN CASA',
'E', 'PARCELA CON CASA',
'DESCONOCIDA'
) AS "DESCRIPCION_TIPO",
COUNT (nro_propiedad) AS "TOTAL_PROPIEDADES",
TO_CHAR(ROUND(AVG(valor_arriendo)),'L999G999G999') AS "PROMEDIO_ARRIENDO",
LPAD(TO_CHAR(ROUND(AVG(superficie), 2), '999G999D00'), 20, ' ') AS "PROMEDIO_SUPERFICIE",
TO_CHAR(ROUND(AVG(valor_arriendo)/ AVG(superficie)), 'L999G999G999') AS "VALOR_ARRIENDO_M2",
(CASE
WHEN AVG(valor_arriendo)/ AVG(superficie) < 5000 THEN 'Económico'
WHEN (AVG(valor_arriendo) / AVG(superficie)) BETWEEN 5000 AND 10000 THEN 'Medio'
ELSE 'Alto'
END)AS "CLASIFICACION"
FROM 
propiedad
GROUP BY
id_tipo_propiedad
HAVING
(AVG(valor_arriendo) / AVG(superficie)) > 1000
ORDER BY 
(AVG(valor_arriendo) / AVG(superficie)) DESC;














