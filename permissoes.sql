-- 1. Criar usuario da aplicacao
CREATE ROLE app_reservas LOGIN PASSWORD '@Chico2026';

-- 2. Permitir acesso ao schema public
GRANT USAGE ON SCHEMA public TO app_reservas;

-- 3. Remover acesso direto as tabelas
REVOKE ALL ON ALL TABLES IN SCHEMA public
FROM app_reservas;

-- 4. Permitir consulta nas views
GRANT SELECT ON
    v_agenda_dia,
    v_reservas_usuario,
    mv_ocupacao_mensal
TO app_reservas;

-- 5. Permitir execucao das funcoes
GRANT EXECUTE ON FUNCTION
    criar_reserva(INT, INT, TIMESTAMPTZ, TIMESTAMPTZ)
TO app_reservas;

GRANT EXECUTE ON FUNCTION
    cancelar_reserva(INT)
TO app_reservas;

GRANT EXECUTE ON FUNCTION
    taxa_ocupacao(INT, DATE)
TO app_reservas;