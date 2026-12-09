-- Funcao responsavel por registrar operacoes nas reservas
CREATE OR REPLACE FUNCTION registrar_log_reserva()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN

        INSERT INTO log_reserva (
            reserva_id,
            operacao,
            dados_anteriores,
            dados_novos
        )
        VALUES (
            NEW.reserva_id,
            'INSERT',
            NULL,
            to_jsonb(NEW)
        );

    ELSIF TG_OP = 'UPDATE' THEN

        INSERT INTO log_reserva (
            reserva_id,
            operacao,
            dados_anteriores,
            dados_novos
        )
        VALUES (
            NEW.reserva_id,
            CASE
                WHEN OLD.status = 'ATIVA'
                 AND NEW.status = 'CANCELADA'
                THEN 'CANCELAMENTO'
                ELSE 'UPDATE'
            END,
            to_jsonb(OLD),
            to_jsonb(NEW)
        );

    END IF;

    RETURN NEW;
END;
$$;

-- Trigger executado apos insercoes ou atualizacoes
CREATE TRIGGER trigger_auditoria_reserva
AFTER INSERT OR UPDATE ON reserva
FOR EACH ROW
EXECUTE FUNCTION registrar_log_reserva();