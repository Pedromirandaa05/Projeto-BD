-- View materializada para ocupacao mensal das salas
CREATE MATERIALIZED VIEW mv_ocupacao_mensal AS
SELECT
    s.sala_id,
    s.codigo AS codigo_sala,
    s.nome AS nome_sala,
    DATE_TRUNC('month', lower(r.periodo)) AS mes,
    COUNT(r.reserva_id) AS quantidade_reservas,
    SUM(
        EXTRACT(EPOCH FROM (
            upper(r.periodo) - lower(r.periodo)
        )) / 3600
    ) AS total_horas_ocupadas
FROM sala s
LEFT JOIN reserva r
    ON s.sala_id = r.sala_id
    AND r.status = 'ATIVA'
GROUP BY
    s.sala_id,
    s.codigo,
    s.nome,
    DATE_TRUNC('month', lower(r.periodo));