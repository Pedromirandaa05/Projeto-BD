CREATE OR REPLACE FUNCTION criar_reserva(
    p_usuario_id INT,
    p_sala_id INT,
    p_inicio TIMESTAMPTZ,
    p_fim TIMESTAMPTZ
)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_reserva_id INT;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM usuario
        WHERE usuario_id = p_usuario_id
    ) THEN
        RAISE EXCEPTION 'Usuario nao encontrado.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM sala
        WHERE sala_id = p_sala_id
          AND ativa = TRUE
    ) THEN
        RAISE EXCEPTION 'Sala nao encontrada ou inativa.';
    END IF;

    IF p_inicio IS NULL
       OR p_fim IS NULL
       OR p_fim <= p_inicio THEN
        RAISE EXCEPTION 'Periodo de reserva invalido.';
    END IF;

    INSERT INTO reserva (
        usuario_id,
        sala_id,
        periodo
    )
    VALUES (
        p_usuario_id,
        p_sala_id,
        tstzrange(p_inicio, p_fim, '[)')
    )
    RETURNING reserva_id INTO v_reserva_id;

    RETURN v_reserva_id;
END;
$$;