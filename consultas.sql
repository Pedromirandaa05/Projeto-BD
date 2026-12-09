--Consulta 1 - JOIN - Reservas com informacoes dos usuarios e das salas

SELECT
    r.reserva_id,
    u.nome AS usuario,
    s.codigo AS sala,
    s.nome AS nome_sala,
    lower(r.periodo) AS inicio,
    upper(r.periodo) AS fim,
    r.status
FROM reserva r
INNER JOIN usuario u
    ON r.usuario_id = u.usuario_id
INNER JOIN sala s
    ON r.sala_id = s.sala_id
ORDER BY inicio;

--Consulta 2 - GROUP BY e HAVING - Usuarios com pelo menos duas reservas cadastradas

SELECT
    u.usuario_id,
    u.nome AS usuario,
    COUNT(r.reserva_id) AS quantidade_reservas
FROM usuario u
INNER JOIN reserva r
    ON u.usuario_id = r.usuario_id
GROUP BY
    u.usuario_id,
    u.nome
HAVING COUNT(r.reserva_id) >= 2
ORDER BY quantidade_reservas DESC;

--Consulta 3 - Subconsulta - salas que possuem mais reservas do que a media de reservas por sala.

SELECT
    s.sala_id,
    s.codigo AS sala,
    s.nome AS nome_sala,
    COUNT(r.reserva_id) AS quantidade_reservas
FROM sala s
LEFT JOIN reserva r
    ON s.sala_id = r.sala_id
GROUP BY
    s.sala_id,
    s.codigo,
    s.nome
HAVING COUNT(r.reserva_id) > (
    SELECT AVG(quantidade)
    FROM (
        SELECT COUNT(r2.reserva_id) AS quantidade
        FROM sala s2
        LEFT JOIN reserva r2
            ON s2.sala_id = r2.sala_id
        GROUP BY s2.sala_id
    ) AS media_salas
)
ORDER BY quantidade_reservas DESC;

--Consulta 4 - CTE - quantas reservas cada sala possui e mostrar somente aquelas com pelo menos uma reserva.

WITH reservas_por_sala AS (
    SELECT
        s.sala_id,
        s.codigo AS sala,
        s.nome AS nome_sala,
        COUNT(r.reserva_id) AS quantidade_reservas
    FROM sala s
    LEFT JOIN reserva r
        ON s.sala_id = r.sala_id
    GROUP BY
        s.sala_id,
        s.codigo,
        s.nome
)
SELECT
    sala_id,
    sala,
    nome_sala,
    quantidade_reservas
FROM reservas_por_sala
WHERE quantidade_reservas > 0
ORDER BY quantidade_reservas DESC;

--Consulta 5 - Rank() - ranking das salas de acordo com a quantidade de reservas cadastradas.

SELECT
    s.sala_id,
    s.codigo AS sala,
    s.nome AS nome_sala,
    COUNT(r.reserva_id) AS quantidade_reservas,
    RANK() OVER (
        ORDER BY COUNT(r.reserva_id) DESC
    ) AS ranking
FROM sala s
LEFT JOIN reserva r
    ON s.sala_id = r.sala_id
GROUP BY
    s.sala_id,
    s.codigo,
    s.nome
ORDER BY ranking;
