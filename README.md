# Ingesta incremental de transacciones con Pentaho

Práctica de Ciencia de Datos de la Universidad Indoamérica. **Cristopher Freire**. El flujo lee versiones de transacciones desde PostgreSQL, conserva la última por clave y actualiza una tabla de staging. El lote inicial contiene 13 versiones de 10 transacciones ficticias.

## Archivos de la entrega

- [Transformación para Spoon](pentaho/TR_Ingesta_Masiva_Transacciones.ktr)
- [Scripts de origen, datos de prueba, staging y verificación](sql/)
- [Informe en Word](docs/Informe_Ingesta_Masiva_Pentaho.docx) y [criterios de calidad en PDF](docs/Criterios_de_calidad.pdf)
- [Diseño del flujo](evidencias/01_diseno.png), [métricas de la reejecución](evidencias/02_ejecucion.png), [resultado SQL](evidencias/03_verificacion_sql.png) y [métricas de la carga inicial](evidencias/carga_inicial.log)

## Reproducir la práctica

Se utilizó PostgreSQL 17 y Pentaho Data Integration 11.0.0.2-294, con el controlador JDBC de PostgreSQL instalado en PDI. La instancia de esta entrega escucha en 127.0.0.1, puerto **55437**. Para usar otra instancia, ajusta el puerto en las propiedades de Pentaho.

1. Crea dos bases con los nombres `db_origen_oltp` y `db_dw_staging`.
2. En la base de origen ejecuta [01_origen.sql](sql/01_origen.sql) y luego [02_datos_prueba.sql](sql/02_datos_prueba.sql). En la de destino ejecuta [03_staging.sql](sql/03_staging.sql). Puedes hacerlo desde el Query Tool de pgAdmin.
3. En el archivo privado `.kettle/kettle.properties` del perfil que usa Spoon, define `PGHOST`, `PGPORT`, `PGUSER` y `PDI_PG_PASSWORD` con los valores del servidor. El usuario necesita leer el origen y leer y escribir en staging. Reinicia Spoon si estaba abierto al editar las propiedades.
4. Abre la transformación en Spoon. Pulsa **F9**, elige **Pentaho local** y pulsa **Run**. En **Execution Results → Step Metrics** revisa los conteos y la columna **Errors**.
5. Ejecuta [04_verificacion.sql](sql/04_verificacion.sql) en la base de destino. La primera consulta lista las filas y la segunda comprueba el recuento, la unicidad, los valores imputados y la marca de agua.
6. Ejecuta el flujo otra vez. El filtro inclusivo recupera la última versión del límite. PostgreSQL conserva el registro existente cuando sus valores coinciden.

## Resultados comprobados

| Comprobación | Resultado observado |
| --- | --- |
| Primera ejecución | 13 versiones leídas, 10 filas entregadas al destino, 0 errores |
| Datos en staging | 10 filas y 10 claves distintas, 0 duplicados, 0 montos o estados inválidos |
| Imputación | 1002 quedó con monto 0,00. Las claves 1003, 1005 y 1006 quedaron con estado «No Registrado» |
| Segunda ejecución sin cambios de origen | 1 fila releída en el límite, 10 filas finales, 0 errores |
| Marca de agua del lote de entrega | 2026-10-04 11:30:00 |

En una prueba adicional se copiaron ambas bases y se incorporaron dos versiones con fecha 2026-10-05 a las 12:00. La primera actualizó la transacción 1001 a 90,00 y la segunda añadió la 1011 por 15,00. La extracción leyó tres filas contando la del límite anterior. El destino de prueba terminó con 11 claves. Las dos bases de la entrega conservan el lote original.

El origen debe actualizar su marca temporal al modificar un registro. Un dato que llegue con fecha anterior al máximo de staging requiere reprocesar ese intervalo.
