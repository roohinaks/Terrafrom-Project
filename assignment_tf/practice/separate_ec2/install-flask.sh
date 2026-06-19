#!/bin/bash

set -ex

#-----------------------------------------System Upadate
sudo apt-get update -y

#---------------------------------------------Install packages and dependencies
sudo apt-get install -y python3 python3-pip python3-venv

#------------------------------------------------------git clone
cd /home/ubuntu

if [ ! -d "terraform-application" ]; then
   git clone https://github.com/roohinaks/terraform-application.git
fi
cd terraform-application

cd backend
python3 -m venv venv
./venv/bin/pip install --upgrade pip
./venv/bin/pip install flask

./venv/bin/python3 app.py

#------------------------------------------------------------------
echo "Installation completed ... Application running under ubuntu user on port 8000"
