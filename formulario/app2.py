from flask import Flask, render_template, request, redirect
import mysql.connector
import os

app = Flask(__name__)

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "mysql_principal"),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", "root"),
    "database": os.getenv("DB_NAME", "informacion"),
    "port": int(os.getenv("DB_PORT", "3306")),
}

@app.route("/")
def index():
    return render_template("index.html")
    

@app.route("/agregar", methods=["POST"])
def agregar():
    nombre = request.form["nombre"]
    correo = request.form["correo"]
    formacion = request.form["formacion"]
    experiencia = request.form["experiencia"]

    # Se crea la conexión para cada solicitud para evitar reutilizar
    # conexiones cerradas o inválidas entre réplicas de la aplicación.
    conexion = mysql.connector.connect(**DB_CONFIG)
    cursor = conexion.cursor()
    cursor.execute(
        "INSERT INTO informacion (nombre, correo, formacion,experiencia) VALUES (%s, %s, %s,%s)",
        (nombre, correo, formacion,experiencia)
    )
    conexion.commit() # Guarda permanentemente los cambios realizados en la base de datos.
    cursor.close()
    conexion.close()

    return redirect("/") #envía al navegador nuevamente a la ruta principal

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
