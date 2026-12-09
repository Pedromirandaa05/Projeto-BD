-- Funcao que verifica o limite de reservas por usuario
CREATE OR REPLACE FUNCTION verificar_limite_reservas()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_quantidade INT;
BEGIN
    IF upper(NEW.periodo) > CURRENT_TIMESTAMP THEN

        PERFORM 1
        FROM usuario
        WHERE usuario_id = NEW.usuario_id
        FOR UPDATE;

        SELECT COUNT(*)
        INTO v_quantidade
        FROM reserva
        WHERE usuario_id = NEW.usuario_id
          AND status = 'ATIVA'
          AND upper(periodo) > CURRENT_TIMESTAMP;

        IF v_quantidade >= 3 THEN
            RAISE EXCEPTION
                'Usuario ja possui o limite de 3 reservas futuras ativas.';
        END IF;

    END IF;

    RETURN NEW;
END;
$$;