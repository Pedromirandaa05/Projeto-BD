-- Geracao de 10.000 reservas de teste

INSERT INTO reserva (
    usuario_id,
    sala_id,
    periodo,
    status
)
SELECT
    1 + ((n - 1) % 5) AS usuario_id,

    1 + ((n - 1) % 5) AS sala_id,

    tstzrange(
        TIMESTAMPTZ '2025-01-01 08:00:00-03'
            + (((n - 1) / 5) * INTERVAL '2 hours'),

        TIMESTAMPTZ '2025-01-01 10:00:00-03'
            + (((n - 1) / 5) * INTERVAL '2 hours'),

        '[)'
    ),

    'ATIVA'

FROM generate_series(1, 10000) AS serie(n);
