#!/bin/bash
nginx -t

service nginx restart
update-rc.d nginx defaults

service nginx status
curl -H 'Host: static.K30.com' http://localhost/orion/