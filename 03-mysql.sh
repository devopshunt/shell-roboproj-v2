#!/bin/bash

source ./common.sh

check_root

dnf install mysql-server -y &>> $LOGS_FILE
systemctl enable mysqld &>> $LOGS_FILE
systemctl start mysqld
VALIDATE $? "Enable and start MYSQL Server"

mysql_secure_installation --set-root-pass RoboShop@1
VALIDATE $? "Setting up root password"

print_total_time