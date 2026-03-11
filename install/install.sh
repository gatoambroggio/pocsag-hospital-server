#!/bin/bash

echo "Installing POCSAG Hospital Server"

apt update

apt install -y \
nodejs \
npm \
mariadb-server \
rtl-sdr \
sox \
git \
cmake \
build-essential \
gnuradio

cd /opt
git clone https://github.com/EliasOenal/multimon-ng.git

cd multimon-ng
mkdir build
cd build

cmake ..
make
make install

echo "creating database"

mysql -u root <<EOF

CREATE DATABASE paging;

CREATE USER 'paging'@'localhost' IDENTIFIED BY 'paging123';

GRANT ALL PRIVILEGES ON paging.* TO 'paging'@'localhost';

FLUSH PRIVILEGES;

EOF

echo "done"
