-- View para consultar a agenda das salas
CREATE OR REPLACE VIEW v_agenda_dia AS
SELECT
    r.reserva_id,
    s.sala_id,
    s.codigo AS codigo_sala,
    s.nome AS nome_sala,
    s.tipo AS tipo_sala,
    u.usuario_id,
    u.nome AS nome_usuario,
    lower(r.periodo) AS inicio,
    upper(r.periodo) AS fim,
    r.periodo
FROM reserva r
INNER JOIN sala s
    ON r.sala_id = s.sala_id
INNER JOIN usuario u
    ON r.usuario_id = u.usuario_id
WHERE r.status = 'ATIVA';

-- View para consultar as reservas dos usuarios
CREATE OR REPLACE VIEW v_reservas_usuario AS
SELECT
    u.usuario_id,
    u.nome AS nome_usuario,
    u.email,
    r.reserva_id,
    s.codigo AS codigo_sala,
    s.nome AS nome_sala,
    lower(r.periodo) AS inicio,
    upper(r.periodo) AS fim,
    r.status,
    r.data_criacao
FROM usuario u
INNER JOIN reserva r
    ON u.usuario_id = r.usuario_id
INNER JOIN sala s
    ON r.sala_id = s.sala_id;