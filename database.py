import mysql.connector
from mysql.connector import Error

def get_connection():
    """
    Establece y retorna la conexión a la base de datos MySQL local.
    """
    try:
        connection = mysql.connector.connect(
            host='localhost',
            port=3307,
            database='control_proyectos_academicos',
            user='root',
            password='' 
        )
        if connection.is_connected():
            return connection
    except Error as e:
        print(f"Fallo de auditoría - Error crítico al conectar a MySQL: {e}")
        return None