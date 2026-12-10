#!/bin/bash

app_name=frontend
source ./common.sh
check_root

dnf module disable nginx -y &>> $LOGS_FILE
dnf module enable nginx:1.24 -y &>> $LOGS_FILE
dnf install nginx -y &>> $LOGS_FILE
VALIDATE $? "Installing Nginx"

rm -rf /usr/share/nginx/html/* 
VALIDATE $? "Installing Nginx"


curl -o /tmp/frontend.zip https://roboshop-artifacts.s3.amazonaws.com/frontend-v3.zip
cd /usr/share/nginx/html 
unzip /tmp/frontend.zip
VALIDATE $? "Downloaded and extracted frontend code"

rm -rf /etc/nginx/nginx.conf &>> $LOGS_FILE
VALIDATE $? "Removing default config"

cp $SCRIPT_DIR/nginx.conf /etc/nginx/nginx.conf &>> $LOGS_FILE
VALIDATE $? "Copying custom config file"

systemctl restart nginx &>> $LOGS_FILE
systemctl enable nginx
VALIDATE $? "Restarting n Enabling service" 

print_total_time

