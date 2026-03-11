#!/bin/bash

echo "================================="
echo "POCSAG HOSPITAL SERVER INSTALLER"
echo "================================="

sleep 2

apt update

apt install -y \
apache2 \
mariadb-server \
php \
php-mysql \
php-cli \
php-curl \
php-xml \
php-mbstring \
nodejs \
npm \
git \
wget \
build-essential \
cmake \
sox \
rtl-sdr \
gnuradio \
asterisk

echo "instalando multimon-ng"

cd /opt

git clone https://github.com/EliasOenal/multimon-ng.git

cd multimon-ng
mkdir build
cd build

cmake ..
make
make install

echo "instalando encoder POCSAG"

cd /opt

git clone https://github.com/keithdoggett/gr-pocsag.git

echo "instalando FreePBX"

cd /usr/src

wget http://mirror.freepbx.org/modules/packages/freepbx/freepbx-16.0-latest.tgz

tar xvf freepbx-16.0-latest.tgz

cd freepbx

./start_asterisk start
./install -n

echo "creando base de datos"

mysql -u root <<EOF

CREATE DATABASE paging;

CREATE USER 'paging'@'localhost' IDENTIFIED BY 'paging123';

GRANT ALL PRIVILEGES ON paging.* TO 'paging'@'localhost';

FLUSH PRIVILEGES;

EOF

mysql -u paging -ppaging123 paging <<EOF

CREATE TABLE capcodes(
id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(100),
capcode INT
);

CREATE TABLE queue(
id INT AUTO_INCREMENT PRIMARY KEY,
capcode INT,
message TEXT,
priority INT,
status VARCHAR(20)
);

CREATE TABLE logs(
id INT AUTO_INCREMENT PRIMARY KEY,
capcode INT,
message TEXT,
sent DATETIME DEFAULT CURRENT_TIMESTAMP
);

EOF

echo "instalando dashboard"

mkdir -p /opt/pocsag/dashboard
mkdir -p /opt/pocsag/api

cat << 'EOF' > /opt/pocsag/dashboard/server.js

const express=require("express");
const http=require("http");
const socket=require("socket.io");

const app=express();
const server=http.createServer(app);
const io=socket(server);

app.use(express.static(__dirname+"/public"));

setInterval(()=>{

io.emit("status",{
queue:Math.floor(Math.random()*20),
tx:"online"
});

},2000);

server.listen(8080);

EOF

mkdir /opt/pocsag/dashboard/public

cat << 'EOF' > /opt/pocsag/dashboard/public/index.html

<html>

<head>
<title>POCSAG NOC</title>
<script src="/socket.io/socket.io.js"></script>
</head>

<body>

<h1>POCSAG Dashboard</h1>

<div id="queue"></div>
<div id="tx"></div>

<script>

const socket=io();

socket.on("status",(d)=>{

document.getElementById("queue").innerHTML="Queue: "+d.queue;
document.getElementById("tx").innerHTML="TX: "+d.tx;

});

</script>

</body>

</html>

EOF

echo "instalando monitor RF"

cat << 'EOF' > /opt/pocsag/monitor.sh

rtl_fm -f 439.9875M -s 22050 | multimon-ng -a POCSAG1200 -

EOF

chmod +x /opt/pocsag/monitor.sh

echo "configurando dialplan paging"

cat << 'EOF' >> /etc/asterisk/extensions_custom.conf

[pocsag]

exten => 700,1,Answer()
 same => n,Playback(beep)
 same => n,Read(MSG,beep,40)
 same => n,System(/opt/pocsag/sendpage.sh 123456 "${MSG}")
 same => n,Hangup()

EOF

asterisk -rx "dialplan reload"

echo "instalacion terminada"

echo ""
echo "FreePBX:"
echo "http://SERVER_IP/admin"
echo ""
echo "Dashboard:"
echo "http://SERVER_IP:8080"
echo ""
