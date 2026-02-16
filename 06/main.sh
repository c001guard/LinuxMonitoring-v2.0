#!/bin/bash

if [ $# != 0 ]; then
    echo "Errol! Script runs without params"
else
    goaccess ../04/*.log --log-format=COMBINED >report.html
fi