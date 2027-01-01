import os

import boto3
from sqlalchemy import URL, create_engine, event
from sqlalchemy.orm import declarative_base, sessionmaker

iam_auth_enabled = (
    os.getenv("DB_IAM_AUTH_ENABLED", "false").lower() == "true"
)

db_user = os.environ["DB_USER"]
db_host = os.environ["DB_HOST"]
db_port = int(os.environ["DB_PORT"])

connect_args = {}

if iam_auth_enabled:
    region = os.environ["AWS_REGION"]
    rds_client = boto3.client("rds", region_name=region)
    connect_args["sslmode"] = "require"
    db_password = None
else:
    db_password = os.environ["DB_PASSWORD"]

DATABASE_URL = URL.create(
    drivername="postgresql+psycopg",
    username=db_user,
    password=db_password,
    host=db_host,
    port=db_port,
    database=os.environ["DB_NAME"],
)

engine = create_engine(
    DATABASE_URL,
    connect_args=connect_args,
)


if iam_auth_enabled:

    @event.listens_for(engine, "do_connect")
    def generate_iam_auth_token(dialect, connection_record, cargs, cparams):
        token = rds_client.generate_db_auth_token(
            DBHostname=db_host,
            Port=db_port,
            DBUsername=db_user,
            Region=region,
        )

        cparams["password"] = token


SessionLocal = sessionmaker(
    bind=engine,
    autocommit=False,
    autoflush=False,
)

Base = declarative_base()


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
