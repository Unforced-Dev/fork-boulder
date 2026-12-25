#!/bin/bash
# Boulder County block groups/tracts + Boulder city rows from ACS 2020-2024, plus PUMS microdata, LODES commutes, TIGER shapes.
R="$(dirname "$0")/../data/raw"; B=https://www2.census.gov
acs(){ curl -s -m 100 --retry 3 $B/programs-surveys/acs/summary_file/2024/table-based-SF/data/5YRData/acsdt5y2024-$1.dat | awk 'NR==1||/^(1500000US08013|1400000US08013|1600000US0807850|0500000US08013)/' > $R/acs/$1.dat; echo "$1 $(wc -l <$R/acs/$1.dat)"; }
get(){ curl -s -m 110 --retry 3 -o $R/dl/$(basename $1) $1; ls -la $R/dl/$(basename $1) | awk '{print $5,$9}'; }
export -f acs get; export R B
(printf 'acs %s\n' b01001 b01003 b19001 b19013 b25003 b25063 b25064 b25075 b25077 b11016 b25024 b15003 b23025 b03002 b25070 b08301 b25004 b25002 b19083 b17001 b25010 b26001 b14007 b07003 b25118
printf 'get %s\n' $B/programs-surveys/acs/data/pums/2024/5-Year/csv_hco.zip $B/programs-surveys/acs/data/pums/2024/5-Year/csv_pco.zip $B/geo/tiger/TIGER2024/BG/tl_2024_08_bg.zip https://lehd.ces.census.gov/data/lodes/LODES8/co/od/co_od_main_JT00_2023.csv.gz https://lehd.ces.census.gov/data/lodes/LODES8/co/wac/co_wac_S000_JT00_2023.csv.gz https://lehd.ces.census.gov/data/lodes/LODES8/co/rac/co_rac_S000_JT00_2023.csv.gz https://lehd.ces.census.gov/data/lodes/LODES8/co/co_xwalk.csv.gz $B/geo/docs/maps-data/data/rel2020/2020_Census_Tract_to_2020_PUMA.txt) | xargs -P10 -I{} bash -c '{}'
