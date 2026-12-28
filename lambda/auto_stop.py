import os
import boto3


def lambda_handler(event, context):
    instance_id = os.environ["INSTANCE_ID"]
    ec2 = boto3.client("ec2")
    response = ec2.stop_instances(InstanceIds=[instance_id])
    return {"action": "stop", "instance_id": instance_id, "state": response["StoppingInstances"][0]["CurrentState"]["Name"]}
