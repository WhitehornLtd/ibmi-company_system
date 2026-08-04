#!/bin/bash
su - db2inst1 -c "db2 connect to CMPSYSDB && db2 -tvf /var/custom/seed.sql && db2 connect reset"
