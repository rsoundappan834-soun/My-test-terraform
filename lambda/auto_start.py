import os
import boto3


def lambda_handler(event, context):
    instance_id = os.environ["INSTANCE_ID"]
    ec2 = boto3.client("ec2")
    response = ec2.start_instances(InstanceIds=[instance_id])
    return {"action": "start", "instance_id": instance_id, "state": response["StartingInstances"][0]["CurrentState"]["Name"]}
