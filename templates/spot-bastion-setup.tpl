#!/bin/bash
# spot-bastion-setup.tpl

# Enable strict error handling
set -euo pipefail

# Metadata v2 compatible retrieval
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_DNS=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-hostname)

# If public DNS isn't available (VPC without internet gateway), fall back to private DNS
if [ -z "$INSTANCE_DNS" ] || [ "$INSTANCE_DNS" = "ip-" ]; then
    INSTANCE_DNS=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-hostname)
fi

# Route53 parameters from template variables
ROUTE53_ZONE_ID="${route53_zone_id}"
RECORD_NAME="spot-bastion.${route53_zone_name}"

# Create temporary JSON files
TEMP_CHANGE=$(mktemp)
TEMP_OUTPUT=$(mktemp)

cat > $TEMP_CHANGE << EOF
{
    "Comment": "Update spot bastion CNAME record",
    "Changes": [
        {
            "Action": "UPSERT",
            "ResourceRecordSet": {
                "Name": "$RECORD_NAME",
                "Type": "CNAME",
                "TTL": 300,
                "ResourceRecords": [
                    {
                        "Value": "$INSTANCE_DNS"
                    }
                ]
            }
        }
    ]
}
EOF

# Update Route53 record
echo "Updating Route53 record $RECORD_NAME to point to $INSTANCE_DNS"
aws route53 change-resource-record-sets \
    --hosted-zone-id $ROUTE53_ZONE_ID \
    --change-batch file://$TEMP_CHANGE > $TEMP_OUTPUT

# Check if the update was successful
CHANGE_ID=$(jq -r '.ChangeInfo.Id' $TEMP_OUTPUT)
if [ -n "$CHANGE_ID" ] && [ "$CHANGE_ID" != "null" ]; then
    echo "Successfully initiated Route53 update. Change ID: $CHANGE_ID"

    # Wait for the change to be propagated (optional)
    echo "Waiting for Route53 change to propagate..."
    aws route53 wait resource-record-sets-changed --id $CHANGE_ID
    echo "Route53 update completed successfully."
else
    echo "Failed to update Route53 record"
    exit 1
fi

# Clean up temporary files
rm -f $TEMP_CHANGE $TEMP_OUTPUT

echo "Spot bastion setup completed successfully at $(date)"
