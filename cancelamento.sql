CREATE OR REPLACE FUNCTION cancelar_reserva(
    p_reserva_id INT
)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
    v_status status_reserva;
BEGIN
    -- Verifica se a reserva existe
    SELECT status
    INTO v_status
    FROM reserva
    WHERE reserva_id = p_reserva_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reserva nao encontrada.';
    END IF;

    -- Verifica se ja foi cancelada
    IF v_status = 'CANCELADA' THEN
        RAISE EXCEPTION 'Esta reserva ja foi cancelada.';
    END IF;

    -- Atualiza o status da reserva
    UPDATE reserva
    SET status = 'CANCELADA'
    WHERE reserva_id = p_reserva_id;

    RETURN 'Reserva cancelada com sucesso.';
END;
$$;