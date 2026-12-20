
import os
import json
import boto3
import pymysql

from flask import Flask, render_template, request, redirect, url_for

app = Flask(__name__)


def get_db_connection():
    secret_arn = os.environ.get("DB_SECRET_ARN")
    db_host = os.environ.get("DB_HOST")

    if not secret_arn or not db_host:
        raise RuntimeError("Database environment variables are missing")

    region = os.environ.get("AWS_DEFAULT_REGION", "ap-south-1")

    # Retrieve credentials from AWS Secrets Manager
    client = boto3.client("secretsmanager", region_name=region)

    response = client.get_secret_value(SecretId=secret_arn)
    secret = json.loads(response["SecretString"])

    # Connect to MySQL RDS
    connection = pymysql.connect(
        host=db_host,
        user=secret["username"],
        password=secret["password"],
        port=int(os.environ.get("DB_PORT", "3306")),
        database="employee_db",
        cursorclass=pymysql.cursors.DictCursor,
        charset="utf8mb4",
        connect_timeout=10
    )

    return connection


def initialize_database():
    connection = get_db_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS employees (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    name VARCHAR(100) NOT NULL,
                    email VARCHAR(150) NOT NULL,
                    department VARCHAR(100) NOT NULL,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                )
            """)
        connection.commit()
    finally:
        connection.close()


@app.route("/")
def index():
    connection = get_db_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM employees ORDER BY id DESC"
            )
            employees = cursor.fetchall()
    finally:
        connection.close()

    return render_template("index.html", employees=employees)


@app.route("/add", methods=["GET", "POST"])
def add_employee():
    if request.method == "POST":
        name = request.form["name"]
        email = request.form["email"]
        department = request.form["department"]

        connection = get_db_connection()

        try:
            with connection.cursor() as cursor:
                cursor.execute(
                    """
                    INSERT INTO employees (name, email, department)
                    VALUES (%s, %s, %s)
                    """,
                    (name, email, department)
                )

            connection.commit()
        finally:
            connection.close()

        return redirect(url_for("index"))

    return render_template("add_employee.html")


@app.route("/health")
def health():
    return "healthy", 200


if __name__ == "__main__":
    initialize_database()
    app.run(host="0.0.0.0", port=5000, debug=False)
