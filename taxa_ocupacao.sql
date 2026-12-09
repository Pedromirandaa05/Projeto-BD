CREATE OR REPLACE FUNCTION taxa_ocupacao(
    p_sala_id INT,
    p_mes DATE
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    v_horas_ocupadas NUMERIC;
    v_horas_disponiveis NUMERIC;
    v_dias_uteis INT;
BEGIN
    -- Verifica se a sala existe
    IF NOT EXISTS (
        SELECT 1
        FROM sala
        WHERE sala_id = p_sala_id
    ) THEN
        RAISE EXCEPTION 'Sala nao encontrada.';
    END IF;

    -- Calcula os dias uteis do mes
    SELECT COUNT(*)
    INTO v_dias_uteis
    FROM generate_series(
        date_trunc('month', p_mes::timestamp),
        (date_trunc('month', p_mes::timestamp)
            + INTERVAL '1 month - 1 day')::date,
        INTERVAL '1 day'
    ) AS dia
    WHERE EXTRACT(ISODOW FROM dia) BETWEEN 1 AND 5;

    -- Calcula a disponibilidade mensal
    v_horas_disponiveis := v_dias_uteis * 8;

    -- Soma as horas das reservas ativas no mes
    SELECT COALESCE(
        SUM(
            EXTRACT(EPOCH FROM (
                upper(periodo) - lower(periodo)
            )) / 3600
        ), 0
    )
    INTO v_horas_ocupadas
    FROM reserva
    WHERE sala_id = p_sala_id
      AND status = 'ATIVA'
      AND periodo && tstzrange(
          date_trunc('month', p_mes::timestamp)
              AT TIME ZONE 'America/Fortaleza',
          (date_trunc('month', p_mes::timestamp)
              + INTERVAL '1 month')
              AT TIME ZONE 'America/Fortaleza',
          '[)'
      );

    -- Retorna o percentual de ocupacao
    IF v_horas_disponiveis = 0 THEN
        RETURN 0;
    END IF;

    RETURN ROUND(
        (v_horas_ocupadas / v_horas_disponiveis) * 100,
        2
    );
END;
$$;