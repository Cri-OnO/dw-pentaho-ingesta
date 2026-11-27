-- Ejecutar en db_origen_oltp.
CREATE TABLE IF NOT EXISTS public.transacciones_origen (
    id_version integer PRIMARY KEY,
    id_transaccion integer NOT NULL,
    id_cliente varchar(50) NOT NULL,
    monto_total numeric(12,2),
    fecha_transaccion date NOT NULL,
    estado varchar(30),
    fecha_actualizacion timestamp(3) NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_origen_actualizacion
    ON public.transacciones_origen (fecha_actualizacion);
