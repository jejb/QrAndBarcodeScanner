#!/bin/bash

##
# datahub contains world airport codes under a public domain licence
#
# Only a small subset have IATA 3 letter codes, so do a simple filter
# for them (note the data is CSV but only contains quotes in the last
# column (mostly) for co-ordinates so no quote processing is currently
# done.
#
# also shorten names by stripping Airport and International Airport
##
curl -L https://datahub.io/core/airport-codes/_r/-/data/airport-codes.csv \
    | grep '^[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[A-Z][A-Z][A-Z],' \
    | sed 's/^[^,]*,[^,]*,\([^,]*\),[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,\([A-Z][A-Z][A-Z]\),[^,]*,[^,]*,"\([^,]*\), \([^,]*\)"/\2,\1,\3,\4/' \
    | sed 's/ Airport,/,/' \
    | sed 's/ International,/,/' > airports.csv
##
# now convert to sqlite3 db
##

sqlite3 <<EOF
create table airport ( code TEXT PRIMARY KEY, name TEXT, lat TEXT, lon TEXT);
.import airports.csv airport
.save app/src/main/assets/airports.db
.q
EOF

