#!/bin/bash

nginx -t 

service php8.4-fpm restart
service nginx restart

update-rc.d nginx defaults
update-rc.d php8.4-fpm defaults

service nginx status
service php8.4-fpm status

ls -l /run/php/php8.4-fpm.sock
