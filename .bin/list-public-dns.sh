#!/bin/bash
imds_token=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
instance_id=$(curl -s -H "X-aws-ec2-metadata-token: $imds_token" http://169.254.169.254/latest/meta-data/instance-id)
aws --profile msc-wr ec2 describe-instances --instance-ids "$instance_id" --query 'Reservations[].Instances[].PublicDnsName'
