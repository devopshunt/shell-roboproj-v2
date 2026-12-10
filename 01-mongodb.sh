#!/bin/bash

source ./common.sh

check_root


cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Adding Mongo Repo"

##INstalling Mongo####
dnf install mongodb -y &>> $LOGS_FILE
VALIDATE $? "Installing MongoDB"

##Enable and Start the service###
systemctl enable --now mongodb
VALIDATE $? "Starting and enabling MongoDB"

###Do the changes in the config file using SED editor###
sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongodb.conf
VALIDATE $? "Allowing remote connections to MongoDB"

systemctl restart mongodb
VALIDATE $? "Restarting MongoDB"

print_total_time