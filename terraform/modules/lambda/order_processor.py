import json
import os
import urllib.error
import urllib.parse
import urllib.request

import boto3

s3 = boto3.client("s3")


def lambda_handler(event, context):
    api_base_url = os.environ["API_BASE_URL"].rstrip("/")
    processed = []

    for record in event.get("Records", []):
        bucket = record["s3"]["bucket"]["name"]
        key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])

        response = s3.get_object(Bucket=bucket, Key=key)
        payload = json.loads(response["Body"].read().decode("utf-8"))

        if isinstance(payload, dict) and "order" in payload:
            payload = payload["order"]

        api_request = urllib.request.Request(
            url=f"{api_base_url}/api/orders",
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )

        try:
            with urllib.request.urlopen(api_request, timeout=15) as api_response:
                result = json.loads(api_response.read().decode("utf-8"))
                processed.append({
                    "key": key,
                    "http_status": api_response.status,
                    "order": result,
                })
        except urllib.error.HTTPError as error:
            body = error.read().decode("utf-8", errors="replace")
            raise RuntimeError(
                f"Order API rejected S3 object {key}: HTTP {error.code}: {body}"
            ) from error

    return {
        "statusCode": 200,
        "processed_count": len(processed),
        "results": processed,
    }
