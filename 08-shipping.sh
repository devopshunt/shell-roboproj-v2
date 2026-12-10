#!/bin/bash

app_name=shipping
MYSQL_HOST=mysql.devopshunt.online
source ./common.sh
check_root

app_setup
java_setup
systemd_setup

dnf install mysql -y &>> $LOGS_FILE
VALIDATE $? "Installing Mysql Client"

mysql -h $MYSQL_HOST -u root -p RoboShop@1 -e "use cities" &>> $LOGS_FILE
if [ $? -ne 0 ]; then
   mysql -h $MYSQL_HOST -u root -p RoboShop@1 < /app/db/schema.sql &>> $LOGS_FILE
   mysql -h $MYSQL_HOST -u root -p RoboShop@1 < /app/db/app-user.sql &>> $LOGS_FILE
   mysql -h $MYSQL_HOST -u root -p RoboShop@1 < /app/db/master-data.sql &>> $LOGS_FILE
   VALIDATE $? "Data Loaded"

else
   echo -e "Data already loaded.... $Y SKIPPING $N"

fi 

app_restart
print_total_time