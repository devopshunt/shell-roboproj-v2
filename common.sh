#!/bin/bash


LOGS_FOLDER="/var/log/roboshop"
sudo mkdir -p $LOGS_FOLDER
sudo chown -R ec2-user:ec2-user $LOGS_FOLDER
sudo chmod -R $LOGS_FOLDER
LOGS_FILE="$LOGS_FOLDER/$0.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
SCRIPT_DIR=$PWD

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

echo -e "$TIMESTAMP [INFO] Script Started"

check_root(){
if [ $USERID -ne 0 ]; then
    echo -e " $TIMESTAMP [ERROR] $R Please run the script with root access $N" | tee -a $LOGS_FILE
    exit 1
fi 
}   

VALIDATE (){
     if [ $1 -ne 0 ]; then
        echo -e "$TIMESTAMP [ERROR] $2 .....$R FAILURE $N" | tee -a $LOGS_FILE
        exit 1   
     else
        echo -e "$TIMESTAMP [INFO] $2 ...$G SUCCESS $N" |tee -a $LOGS_FILE
     fi   
}

print_total_time(){
      echo -e "$TIMESTAMP [INFO] Script Executed in $G $SECONDS seconds $N"
}

app_setup(){
    id roboshop
    if [ $? -ne 0 ]; then
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $LOGS_FILE
        VALIDATE $? "Creating system user roboshop"
    else
        echo  -e "System User Roboshop already created ... $Y SKIPPING $N"
    fi          


    rm -rf /app
    VALIDATE $? "removing the code in folder"

    rm rf /tmp/$app_name.zip
    VALIDATE $? "Removing catalogue zip if exists"

    mkdir -p /app &>> $LOGS_FILE
    VALIDATE $? "creating app directory"


    curl -o /tmp/$app_name.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip &>> $LOGS_FILE
    cd /app 
    unzip /tmp/$app_name.zip &>> $LOGS_FILE
    VALIDATE $? "Download and extract catalogue folder"
}

nodejs_setup(){
    dnf module disable nodejs -y &>> $LOGS_FILE
    dnf module enable nodejs:20 -y &>> $LOGS_FILE
    dnf install nodejs -y &>> $LOGS_FILE
    VALIDATE $? "Installing Nodejs version 20"

    npm install &>> $LOGS_FILE
    VALIDATE $? "Installing the dependencies"
}

systemd_setup(){
    cp $SCRIPT_DIR/$app_name.service /etc/systemd/system/$app_name.service
    VALIDATE $? "Creating custom systemctl service"

    systemctl daemon reload
    systemctl enable $app_name
    VALIDATE $? "Enable $app_name"

}

app_restart(){
    systemctl restart $app_name &>> $LOGS_FILE
    VALIDATE $? "$app_name Restarting catalogue service after changes"
}