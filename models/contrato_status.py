from database.conexao import db, conectar

class ContratoStatus:

    @staticmethod
    def atualizar_status():
        with conectar():
            cursor = db.execute_sql(""" SELECT * FROM public.fn_atualizar_status_contratos() """)
            inadimplentes, regularizados, liquidados = cursor.fetchone()
            return {
                    "inadimplentes": inadimplentes,
                    "regularizados": regularizados,
                    "liquidados"   : liquidados
                   }   