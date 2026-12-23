#!/bin/bash

dnf update -y
dnf install -y httpd

systemctl enable httpd
systemctl start httpd

echo "<h1>Welcome to My AWS Cloud Project</h1>" > /var/www/html/index.html