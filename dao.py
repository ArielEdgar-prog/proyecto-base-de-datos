from database import get_connection
from mysql.connector import Error

class ProyectoDAO:
    
    @staticmethod
    def obtener_reporte_complejo():
        """
        Consume la vista vw_reporte_proyectos para el reporte académico.
        """
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexión a la base de datos"}
            
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT * FROM vw_reporte_proyectos")
            resultados = cursor.fetchall()
            return resultados
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_evaluacion(id_proyecto, tipo_evaluacion, nota, observaciones):
        """
        Ejecuta de forma parametrizada el procedimiento almacenado transaccional.
        """
        conn = get_connection()
        if not conn:
            return False, "Sin conexión a la base de datos"
            
        try:
            cursor = conn.cursor()
            args = (id_proyecto, tipo_evaluacion, nota, observaciones)
            cursor.callproc('sp_registrar_evaluacion', args)
            conn.commit()
            return True, "Evaluación registrada e integridad validada."
        except Error as e:
            return False, f"Error de BD interceptado: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()