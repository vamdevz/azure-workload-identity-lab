import json
import logging
import os

import azure.functions as func
from azure.appconfiguration import AzureAppConfigurationClient
from azure.identity import DefaultAzureCredential
from azure.servicebus import ServiceBusClient, ServiceBusMessage
from azure.storage.blob import BlobServiceClient

app = func.FunctionApp()

credential = DefaultAzureCredential(
    managed_identity_client_id=os.environ.get("AZURE_CLIENT_ID")
)


def get_config_value(key: str) -> str:
    client = AzureAppConfigurationClient(
        os.environ["APPCONFIG_ENDPOINT"],
        credential=credential,
    )
    setting = client.get_configuration_setting(key=key, label="production")
    return setting.value


def write_audit_log(message: str) -> None:
    storage = BlobServiceClient(
        account_url=os.environ["STORAGE_ACCOUNT_URL"],
        credential=credential,
    )
    storage.get_blob_client("audit-logs", "lab-access.log").upload_blob(
        message, overwrite=True
    )


def send_servicebus_event(payload: str) -> None:
    namespace = os.environ["SERVICEBUS_NAMESPACE"]
    with ServiceBusClient(
        fully_qualified_namespace=namespace,
        credential=credential,
    ) as client:
        sender = client.get_queue_sender("patient-events")
        with sender:
            sender.send_messages(ServiceBusMessage(payload))


@app.route(route="health", auth_level=func.AuthLevel.ANONYMOUS)
def health(req: func.HttpRequest) -> func.HttpResponse:
    """Secret-less health check — Storage + App Config only (no SQL password)."""
    logging.info("Lab health check starting")

    max_records = get_config_value("PatientQuery:MaxRecords")
    write_audit_log(f"health-check max_records={max_records}")
    send_servicebus_event(json.dumps({"event": "health_check", "max_records": max_records}))

    body = {
        "status": "ok",
        "message": "Authenticated with user-assigned managed identity — no secrets in code",
        "max_records": max_records,
        "sql_server": os.environ.get("SQL_SERVER"),
        "sql_database": os.environ.get("SQL_DATABASE"),
    }
    return func.HttpResponse(json.dumps(body), mimetype="application/json")
