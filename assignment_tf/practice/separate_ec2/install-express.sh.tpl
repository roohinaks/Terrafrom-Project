#!/bin/bash

set -ex

export BACKEND_URL="http://${backend_ip}:8000/api/submit"

#----------------------------------------------------System Update
sudo apt-get update -y

#---------------------------------------------------Install packages and dependencies
sudo apt-get install -y npm git

#-------------------------------------------------------git clone
cd /home/ubuntu
if [ ! -d "terraform-application" ]; then
   git clone https://github.com/roohinaks/terraform-application.git
fi
cd terraform-application   

#---------------------------------------------------------run frontend
cd frontend
npm install
export BACKEND_URL="$BACKEND_URL"
npm start
