# Subir um container e compilar com ele, sem instalar o node na máquinas.
docker run --rm -it -v $(pwd)/:/usr/src/app -p 3000:3000 node:21 bash