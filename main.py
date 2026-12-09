from conexao import conectar

def menu():
    while True:
        print("\n===== SISTEMA DE RESERVA DE SALAS =====")
        print("1 - Consultar agenda de uma sala")
        print("2 - Criar reserva")
        print("3 - Cancelar reserva")
        print("4 - Relatorio mensal de ocupacao")
        print("0 - Sair")

        opcao = input("\nEscolha uma opcao: ")

        if opcao == "1":
            consultar_agenda()
        elif opcao == "2":
            criar_reserva()
        elif opcao == "3":
            cancelar_reserva()
        elif opcao == "4":
            relatorio_mensal()
        elif opcao == "0":
            print("Encerrando o sistema...")
            break
        else:
            print("Opcao invalida!")

def consultar_agenda():
    print("\n===== CONSULTAR AGENDA =====")

    sala_id = input("Digite o ID da sala: ")
    data = input("Digite a data (AAAA-MM-DD): ")

    conexao = conectar()

    try:
        with conexao.cursor() as cursor:
            cursor.execute("""
                SELECT
                    reserva_id,
                    codigo_sala,
                    nome_sala,
                    nome_usuario,
                    inicio,
                    fim
                FROM v_agenda_dia
                WHERE sala_id = %s
                  AND inicio < (%s::date + INTERVAL '1 day')
                  AND fim > %s::date
                ORDER BY inicio;
            """, (sala_id, data, data))

            resultados = cursor.fetchall()

            print("\n===== RESULTADO DA CONSULTA =====")

            if not resultados:
                print("Nenhuma reserva encontrada para essa sala e data.")
            else:
                for reserva in resultados:
                    print("--------------------------------")
                    print(f"Reserva: {reserva[0]}")
                    print(f"Sala: {reserva[1]} - {reserva[2]}")
                    print(f"Usuario: {reserva[3]}")
                    print(f"Inicio: {reserva[4]}")
                    print(f"Fim: {reserva[5]}")

    except Exception as erro:
        print(f"Erro ao consultar agenda: {erro}")

    finally:
        conexao.close()

def criar_reserva():
    print("\n===== CRIAR RESERVA =====")

    usuario_id = input("Digite o ID do usuario: ")
    sala_id = input("Digite o ID da sala: ")
    inicio = input("Data e hora de inicio (AAAA-MM-DD HH:MM): ")
    fim = input("Data e hora de termino (AAAA-MM-DD HH:MM): ")

    conexao = conectar()

    try:
        with conexao.cursor() as cursor:
            cursor.execute("""
                SELECT criar_reserva(
                    %s,
                    %s,
                    %s::timestamptz,
                    %s::timestamptz
                );
            """, (usuario_id, sala_id, inicio, fim))

            reserva_id = cursor.fetchone()[0]

        conexao.commit()

        print("\nReserva criada com sucesso!")
        print(f"ID da reserva: {reserva_id}")

    except Exception as erro:
        conexao.rollback()
        print(f"\nErro ao criar reserva: {erro}")

    finally:
        conexao.close()

def cancelar_reserva():
    print("\n===== CANCELAR RESERVA =====")

    reserva_id = input("Digite o ID da reserva: ")

    conexao = conectar()

    try:
        with conexao.cursor() as cursor:
            cursor.execute("""
                SELECT cancelar_reserva(%s);
            """, (reserva_id,))

            resultado = cursor.fetchone()[0]

        conexao.commit()

        print(f"\n{resultado}")

    except Exception as erro:
        conexao.rollback()
        print(f"\nErro ao cancelar reserva: {erro}")

    finally:
        conexao.close()

def relatorio_mensal():
    print("\n===== RELATORIO MENSAL DE OCUPACAO =====")

    sala_id = input("Digite o ID da sala: ")
    mes = input("Digite o mes desejado (AAAA-MM): ")

    conexao = conectar()

    try:
        with conexao.cursor() as cursor:
            cursor.execute("""
                SELECT
                    codigo_sala,
                    nome_sala,
                    mes,
                    quantidade_reservas,
                    total_horas_ocupadas
                FROM mv_ocupacao_mensal
                WHERE sala_id = %s
                  AND mes = DATE_TRUNC(
                      'month',
                      %s::date
                  )
                ORDER BY mes;
            """, (sala_id, mes + "-01"))

            resultados = cursor.fetchall()

            print("\n===== RESULTADO DO RELATORIO =====")

            if not resultados:
                print("Nenhum registro encontrado para esse mes.")
            else:
                for registro in resultados:
                    print("--------------------------------")
                    print(f"Sala: {registro[0]} - {registro[1]}")
                    print(f"Mes: {registro[2].strftime('%m/%Y')}")
                    print(f"Quantidade de reservas: {registro[3]}")
                    print(f"Horas ocupadas: {registro[4]:.2f}")

    except Exception as erro:
        print(f"\nErro ao consultar relatorio: {erro}")

    finally:
        conexao.close()

if __name__ == "__main__":
    menu()