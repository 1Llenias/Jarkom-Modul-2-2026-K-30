#!/bin/bash

echo "===Checking Obladi and Desmond Static Web==="
dig @192.226.1.2 vault.K30.com

echo "===Checking Oblada and Molly as Dynamic Web==="
dig @192.226.1.2 core.K30.com

echo "===Checking CNAME Resolver Configuration==="
dig @192.226.1.2 www.K30.com
dig @192.226.1.2 static.K30.com