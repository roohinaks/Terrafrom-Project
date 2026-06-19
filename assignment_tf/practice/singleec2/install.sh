#!/bin/bash

set -ex

export PATH=$PATH:/usr/local/bin

#--------------------System update and installing dependencies-----------------------------------------------
sudo apt-get update -y
sudo apt-get install -y python3 python3-pip python3-venv npm git
sudo npm install -g pm2

#-----------------clone repo-------------------------
cd /home/ubuntu

if [ ! -d "terraform-application" ]; then
    git clone https://github.com/roohinaks/terraform-application.git
fi 
  cd terraform-application    

#---------------Backend-----------------------------------
cd backend
python3 -m venv venv
./venv/bin/pip install --upgrade pip
./venv/bin/pip install flask

pm2 start /home/ubuntu/terraform-application/backend/venv/bin/python --name backend -- app.py

#--------------------Frontend----------------------
cd ../frontend
npm install
pm2 start npm --name frontend -- start

sudo pm2 save
sudo pm2 startup systemd -u ubuntu --hp /home/ubuntu
sudo systemctl enable pm2-ubuntu
sudo systemctl start pm2-ubuntu

#-----------------------------------------------
echo " Installation is completed and the application is running under ubuntu user "
