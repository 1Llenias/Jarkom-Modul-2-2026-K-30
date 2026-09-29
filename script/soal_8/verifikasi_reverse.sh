#!/bin/bash

echo "===Checking Reverse DNS for Abbey==="
dig @192.226.1.3 -x 192.226.2.2

echo "===Checking Reverse DNS for Penny==="
dig @192.226.1.3 -x 192.226.3.2

echo "===Checking Reverse DNS for Obladi==="
dig @192.226.1.3 -x 192.226.1.4

echo "===Checking Reverse DNS for Desmond==="
dig @192.226.1.3 -x 192.226.1.5

echo "===Checking Reverse DNS for Oblada==="
dig @192.226.1.3 -x 192.226.1.6

echo "===Checking Reverse DNS for Molly==="
dig @192.226.1.3 -x 192.226.1.7