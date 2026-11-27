-- Ejecutar en db_dw_staging después de la transformación.
SELECT id_transaccion, id_cliente, monto_total, fecha_transaccion, estado, fecha_actualizacion
FROM public.stg_transacciones ORDER BY id_transaccion;

SELECT count(*) AS filas, count(DISTINCT id_transaccion) AS claves,
       count(*) - count(DISTINCT id_transaccion) AS duplicados,
       count(*) FILTER (WHERE monto_total IS NULL OR estado IS NULL
           OR btrim(estado) IN ('', 'N/A')) AS invalidos,
       count(*) FILTER (WHERE monto_total = 0) AS montos_cero,
       count(*) FILTER (WHERE estado = 'No Registrado') AS estados_imputados,
       max(fecha_actualizacion) AS marca_de_agua
FROM public.stg_transacciones;
