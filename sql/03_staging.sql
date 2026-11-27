-- Ejecutar en db_dw_staging. Table Output escribe las seis columnas físicas.
BEGIN;
CREATE TABLE IF NOT EXISTS public.stg_transacciones (
    id_transaccion integer PRIMARY KEY,
    id_cliente varchar(50) NOT NULL,
    monto_total numeric(12,2) NOT NULL,
    fecha_transaccion date NOT NULL,
    estado varchar(30) NOT NULL,
    fecha_actualizacion timestamp(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_stg_fch_act ON public.stg_transacciones(fecha_actualizacion);

-- La clave única y el bloqueo por transacción protegen relecturas y cargas paralelas.
CREATE OR REPLACE FUNCTION public.aplicar_version_staging()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    PERFORM pg_advisory_xact_lock(1729, NEW.id_transaccion);
    IF EXISTS (SELECT 1 FROM public.stg_transacciones WHERE id_transaccion = NEW.id_transaccion) THEN
        UPDATE public.stg_transacciones
        SET (id_cliente, monto_total, fecha_transaccion, estado, fecha_actualizacion) =
            (NEW.id_cliente, NEW.monto_total, NEW.fecha_transaccion, NEW.estado, NEW.fecha_actualizacion)
        WHERE id_transaccion = NEW.id_transaccion
          AND fecha_actualizacion <= NEW.fecha_actualizacion
          AND (id_cliente, monto_total, fecha_transaccion, estado, fecha_actualizacion)
              IS DISTINCT FROM
              (NEW.id_cliente, NEW.monto_total, NEW.fecha_transaccion, NEW.estado, NEW.fecha_actualizacion);
        RETURN NULL;
    END IF;
    RETURN NEW;
END;
$$;
CREATE OR REPLACE TRIGGER aplicar_version_staging
BEFORE INSERT ON public.stg_transacciones
FOR EACH ROW EXECUTE FUNCTION public.aplicar_version_staging();
COMMIT;
