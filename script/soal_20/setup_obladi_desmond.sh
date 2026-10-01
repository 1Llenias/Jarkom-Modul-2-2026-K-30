#!/bin/bash

apache2ctl configtest || exit 1

a2enmod remoteip
a2enconf remoteip

service apache2 restart
update-rc.d apache2 defaults

service apache2 status

apache2ctl -M | grep remoteip
