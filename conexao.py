import psycopg
import getpass

def conectar():
    senha = getpass.getpass("Digite a senha do banco: ")

    conexao = psycopg.connect(
        host="localhost",
        port="5432",
        dbname="Sistema_reservas",
        user="app_reservas",
        password=senha
    )

    return conexao