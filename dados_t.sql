--1. Cadastro de usuarios
INSERT INTO usuario (nome, email, tipo) VALUES
('Ana Silva', 'ana@email.com', 'ALUNO'),
('Carlos Souza', 'carlos@email.com', 'ALUNO'),
('Mariana Lima', 'mariana@email.com', 'PROFESSOR'),
('Joao Santos', 'joao@email.com', 'PROFESSOR'),
('Administrador Geral', 'admin@email.com', 'ADMINISTRADOR');

--2. Cadastro de salas
INSERT INTO sala (codigo, nome, tipo, capacidade) VALUES
('S101', 'Sala de Aula 101', 'SALA_AULA', 40),
('S102', 'Sala de Aula 102', 'SALA_AULA', 35),
('LAB01', 'Laboratorio de Informatica 01', 'LABORATORIO', 30),
('LAB02', 'Laboratorio de Informatica 02', 'LABORATORIO', 25),
('AUD01', 'Auditorio Principal', 'AUDITORIO', 100);

--3. Cadastro de recursos
INSERT INTO recurso (nome, descricao) VALUES
('Projetor', 'Projetor multimidia'),
('Computador', 'Computador de mesa'),
('Ar-condicionado', 'Sistema de climatizacao'),
('Quadro branco', 'Quadro para escrita'),
('Microfone', 'Microfone para apresentacoes');

--4. Associacao entre salas e recursos
INSERT INTO sala_recurso (sala_id, recurso_id, quantidade) VALUES
(1, 1, 1),
(1, 3, 1),
(1, 4, 1),
(2, 1, 1),
(2, 4, 1),
(3, 2, 30),
(3, 3, 1),
(3, 1, 1),
(4, 2, 25),
(4, 3, 1),
(5, 1, 2),
(5, 3, 2),
(5, 5, 2);