const express=require("express");
const http=require("http");
const socket=require("socket.io");

const app=express();
const server=http.createServer(app);
const io=socket(server);

app.use(express.static("public"));

setInterval(()=>{

io.emit("status",{
queue:Math.floor(Math.random()*20),
tx:"online"
});

},2000);

server.listen(8080);
