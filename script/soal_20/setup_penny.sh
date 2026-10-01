#!/bin/bash

apache2ctl configtest
service php8.4-fpm restart
service apache2 restart

update-rc.d apache2 defaults
update-rc.d php8.4-fpm defaults

service apache2 status
service php8.4-fpm status

curl -I -H 'Host: www.K30.com' http://localhost/
curl -H 'Host: www.K30.com' http://localhost/eternal/