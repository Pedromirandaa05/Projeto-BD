-- indice 1: otimiza a busca por sala, status e data de inicio
CREATE INDEX idx_reserva_sala_status_inicio
ON reserva (
    sala_id,
    status,
    (lower(periodo))
);

-- indice 2: otimiza a busca por usuario, status e data de termino
CREATE INDEX idx_reserva_usuario_status_fim
ON reserva (
    usuario_id,
    status,
    (upper(periodo))
);