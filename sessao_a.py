from conexao import conectar

conexao = conectar()

try:
    with conexao.cursor() as cursor:
        cursor.execute("""
            SELECT criar_reserva(
                1,
                5,
                '2026-12-15 13:00:00-03',
                '2026-12-15 15:00:00-03'
            );
        """)

        print("Reserva A criada!")
        print("ID:", cursor.fetchone()[0])

    input("Pressione ENTER para confirmar a reserva...")
    conexao.commit()
    print("Reserva A confirmada!")

except Exception as erro:
    conexao.rollback()
    print("Erro:", erro)
    print("Motivo:", erro)

finally:
    conexao.close()