#!/bin/bash

#########################################
# AWS Resource Tracker - Advanced
# Author: Ajit
# Tracks AWS resources across all regions
#########################################

OUTPUT_FILE="aws_resource_report.txt"

echo "AWS Resource Report - $(date)" > $OUTPUT_FILE
echo "--------------------------------------" >> $OUTPUT_FILE

# Get all AWS regions
regions=$(aws ec2 describe-regions --query "Regions[*].RegionName" --output text)

echo "" >> $OUTPUT_FILE
echo "Checking resources across all regions..." >> $OUTPUT_FILE

for region in $regions
do
    echo "" >> $OUTPUT_FILE
    echo "Region: $region" >> $OUTPUT_FILE
    echo "------------------------" >> $OUTPUT_FILE

    echo "EC2 Instances:" >> $OUTPUT_FILE
    aws ec2 describe-instances \
    --region $region \
    --query "Reservations[*].Instances[*].InstanceId" \
    --output text >> $OUTPUT_FILE

    echo "" >> $OUTPUT_FILE
    echo "Lambda Functions:" >> $OUTPUT_FILE
    aws lambda list-functions \
    --region $region \
    --query "Functions[*].FunctionName" \
    --output text >> $OUTPUT_FILE
done

echo "" >> $OUTPUT_FILE
echo "S3 Buckets (Global):" >> $OUTPUT_FILE
aws s3 ls >> $OUTPUT_FILE

echo "" >> $OUTPUT_FILE
echo "IAM Users:" >> $OUTPUT_FILE
aws iam list-users \
--query "Users[*].UserName" \
--output text >> $OUTPUT_FILE

echo "" >> $OUTPUT_FILE
echo "Report generated successfully!"	

aws s3 cp /opt/ajit/aws_resource_report.txt s3://ajit-test-bucket-2026/
