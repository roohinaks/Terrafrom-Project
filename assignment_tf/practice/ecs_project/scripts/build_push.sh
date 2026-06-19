#!/bin/bash

set -xe

REGION=$1
ACCOUNT_ID=$2
BACKEND_URI=$3
FRONTEND_URI=$4

# TAG=$(date +%s)
TAG=$5
echo "Using tag: $TAG"

aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

# BACKEND
cd ../backend
docker build -t backend .
docker tag backend $BACKEND_URI:$TAG
docker push $BACKEND_URI:$TAG

# FRONTEND
cd ../frontend
docker build -t frontend .
docker tag frontend $FRONTEND_URI:$TAG
docker push $FRONTEND_URI:$TAG


echo "-----------------------------------"
echo "Backend Image : $BACKEND_URI:$TAG"
echo "Frontend Image: $FRONTEND_URI:$TAG"
echo "-----------------------------------"