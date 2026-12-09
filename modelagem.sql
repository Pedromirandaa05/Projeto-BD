--1. Extensao para permitir EXCLUDE USING gist
CREATE EXTENSION IF NOT EXISTS btree_gist;

--2. Criacao dos tipos ENUM
CREATE TYPE tipo_usuario AS ENUM (
    'ALUNO',
    'PROFESSOR',
    'ADMINISTRADOR'
);

CREATE TYPE tipo_sala AS ENUM (
    'SALA_AULA',
    'LABORATORIO',
    'AUDITORIO'
);

CREATE TYPE status_reserva AS ENUM (
    'ATIVA',
    'CANCELADA'
);

--3. Tabela de usuarios
CREATE TABLE usuario (
    usuario_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    tipo tipo_usuario NOT NULL
);

--4. Tabela de salas
CREATE TABLE sala (
    sala_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    nome VARCHAR(100) NOT NULL,
    tipo tipo_sala NOT NULL,
    capacidade INT NOT NULL CHECK (capacidade > 0),
    ativa BOOLEAN NOT NULL DEFAULT TRUE
);

--5. Tabela de recursos
CREATE TABLE recurso (
    recurso_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) UNIQUE NOT NULL,
    descricao TEXT
);

--6. Tabela associativa sala_recurso
CREATE TABLE sala_recurso (
    sala_id INT NOT NULL,
    recurso_id INT NOT NULL,
    quantidade INT NOT NULL DEFAULT 1
        CHECK (quantidade > 0),

    PRIMARY KEY (sala_id, recurso_id),

    FOREIGN KEY (sala_id)
        REFERENCES sala(sala_id)
        ON DELETE CASCADE,

    FOREIGN KEY (recurso_id)
        REFERENCES recurso(recurso_id)
        ON DELETE RESTRICT
);

--7. Tabela de reservas
CREATE TABLE reserva (
    reserva_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    usuario_id INT NOT NULL,
    sala_id INT NOT NULL,

    periodo TSTZRANGE NOT NULL,

    status status_reserva NOT NULL DEFAULT 'ATIVA',

    data_criacao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (usuario_id)
        REFERENCES usuario(usuario_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (sala_id)
        REFERENCES sala(sala_id)
        ON DELETE RESTRICT,

    CHECK (
        NOT isempty(periodo)
        AND NOT lower_inf(periodo)
        AND NOT upper_inf(periodo)
        AND lower_inc(periodo)
        AND NOT upper_inc(periodo)
    )
);

--8. Impedir reservas simultaneas na mesma sala
ALTER TABLE reserva
ADD CONSTRAINT sem_conflito
EXCLUDE USING gist (
    sala_id WITH =,
    periodo WITH &&
)
WHERE (status = 'ATIVA');

--9. Tabela de auditoria
CREATE TABLE log_reserva (
    log_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    reserva_id INT NOT NULL,

    operacao VARCHAR(20) NOT NULL
        CHECK (operacao IN ('INSERT', 'UPDATE', 'CANCELAMENTO')),

    data_operacao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    dados_anteriores JSONB,
    dados_novos JSONB,

    FOREIGN KEY (reserva_id)
        REFERENCES reserva(reserva_id)
        ON DELETE RESTRICT
);