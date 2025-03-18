#!/bin/bash

# Define the tag key and value
TAG_KEY="Type"
TAG_VALUE="tenant_gpu"

# Find instance IDs with the specific tag
INSTANCE_IDS=$(aws ec2 describe-instances \
    --filters "Name=tag:$TAG_KEY,Values=$TAG_VALUE" "Name=instance-state-name,Values=running" \
    --query "Reservations[*].Instances[*].InstanceId" \
    --output text)

# Check if any instances were found
if [ -z "$INSTANCE_IDS" ]; then
    echo "No running EC2 instances found with tag $TAG_KEY=$TAG_VALUE."
    exit 0
fi

# Terminate the instances
aws ec2 terminate-instances --instance-ids $INSTANCE_IDS

# Output terminated instance IDs
echo "Terminated instances: $INSTANCE_IDS"