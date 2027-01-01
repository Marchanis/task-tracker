
import json
import os
import secrets

import boto3
import psycopg
from psycopg import sql


def get_secret(client, secret_arn):
    response = client.get_secret_value(SecretId=secret_arn)
    return json.loads(response["SecretString"])


def main():
    region = os.environ["AWS_REGION"]
    master_secret_arn = os.environ["MASTER_CREDENTIALS_REF"]
    application_secret_arn = os.environ["APP_CREDENTIALS_REF"]
    database_name = os.environ["DB_NAME"]

    secrets_client = boto3.client("secretsmanager", region_name=region)

    master = get_secret(secrets_client, master_secret_arn)

    app_username = "task_tracker_app"
    app_password = secrets.token_urlsafe(32)

    connection = psycopg.connect(
        host=master["host"],
        port=master.get("port", 5432),
        dbname=database_name,
        user=master["username"],
        password=master["password"],
        sslmode="require",
    )

    try:
        connection.autocommit = True

        with connection.cursor() as cursor:
            cursor.execute(
                sql.SQL("SELECT 1 FROM pg_roles WHERE rolname = {}").format(
                    sql.Literal(app_username)
                )
            )

            role_exists = cursor.fetchone() is not None

            if role_exists:
                cursor.execute(
                    sql.SQL("ALTER ROLE {} WITH LOGIN PASSWORD {}").format(
                        sql.Identifier(app_username),
                        sql.Literal(app_password),
                    )
                )
            else:
                cursor.execute(
                    sql.SQL("CREATE ROLE {} WITH LOGIN PASSWORD {}").format(
                        sql.Identifier(app_username),
                        sql.Literal(app_password),
                    )
                )

            cursor.execute(
                sql.SQL("GRANT CONNECT, TEMPORARY ON DATABASE {} TO {}").format(
                    sql.Identifier(database_name),
                    sql.Identifier(app_username),
                )
            )

            cursor.execute(
                sql.SQL("GRANT rds_iam TO {}").format(
                    sql.Identifier(app_username)
                )
            )

            cursor.execute(
                sql.SQL("GRANT USAGE, CREATE ON SCHEMA public TO {}").format(
                    sql.Identifier(app_username)
                )
            )

            cursor.execute(
                sql.SQL("GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO {}").format(
                    sql.Identifier(app_username)
                )
            )

            cursor.execute(
                sql.SQL("GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO {}").format(
                    sql.Identifier(app_username)
                )
            )

        application_secret = {
            "username": app_username,
            "password": app_password,
        }

        secrets_client.put_secret_value(
            SecretId=application_secret_arn,
            SecretString=json.dumps(application_secret),
        )

        print("Application database user initialized successfully.")

    finally:
        connection.close()


if __name__ == "__main__":
    main()
