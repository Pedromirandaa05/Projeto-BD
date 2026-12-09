from conexao import conectar

conexao = conectar()

try:
    with conexao.cursor() as cursor:
        cursor.execute("""
            SELECT criar_reserva(
                3,
                5,
                '2026-12-15 14:00:00-03',
                '2026-12-15 16:00:00-03'
            );
        """)

        print("Reserva B criada!")
        print("ID:", cursor.fetchone()[0])

    conexao.commit()

except Exception as erro:
    conexao.rollback()
    print("Reserva B rejeitada!")
    print("Motivo:", erro)

finally:
    conexao.close()