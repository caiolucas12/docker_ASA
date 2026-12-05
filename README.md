# Projeto 02 - Docker com Vagrant e Ansible
 
Projeto da disciplina **Administração de Sistemas Abertos** (IFPB - Campus João Pessoa, período 2026.2).
 
Provisiona uma máquina virtual e toda a sua configuração via código, usando **Vagrant**, **Ansible** e **Docker**, para publicar uma aplicação **WordPress** com **Nginx** como proxy.
 
**Equipe:** Gabriel e Caio
 
## Fluxo
 
```
Vagrantfile  ->  playbook_ansible.yml  ->  docker-compose.yml
 (cria a VM)     (configura a VM e        (sobe os containers)
                  instala o Docker)
```
 
1. O `Vagrantfile` cria a VM e executa o Ansible dentro dela.
2. O `playbook_ansible.yml` atualiza o sistema, instala o Docker e o Docker Compose, copia o `docker-compose.yml` e o executa.
3. O `docker-compose.yml` cria os containers, a rede e os volumes.
 
## Arquitetura
 
```
                      Rede Docker: wordpress
        +-----------------------------------------------+
Cliente |                                               |
  :8080 -> webproxy  --TCP/80-->  webserver  ----  database
        |  (nginx)               (apache+php+wp)    (mysql)
        |                            |                 |
        |                        volume app        volume my
        +-----------------------------------------------+
```
 
Somente o container `webproxy` é exposto para fora da rede Docker, na porta **8080**.
 
## Arquivos
 
| Arquivo | Função |
|---|---|
| `Vagrantfile` | VM Debian 12 (`debian/bookworm64`) no VirtualBox, com 1024 MB de RAM, IP `192.168.56.154` e hostname `gabriel.caio` |
| `playbook_ansible.yml` | Update/upgrade, instalação do Docker e Docker Compose, cópia e execução do `docker-compose.yml` |
| `Dockerfile` | Imagem personalizada do nginx com proxy TCP (camada 4) e as ferramentas `ping` e `curl` |
| `docker-compose.yml` | Containers `webproxy`, `webserver` e `database`, volumes `app` e `my` e rede `wordpress` |
 
## Imagem personalizada do Nginx
 
Baseada em `nginx:1.31.10`. Encaminha as conexões recebidas na porta 8080 para `webserver:80` (bloco `stream` do nginx) e inclui `ping` e `curl`.
 
Imagem publicada no Docker Hub: [`caiolucas12/nginx-proxy`](https://hub.docker.com/r/caiolucas12/nginx-proxy)
 
Para gerar e publicar a imagem novamente:
 
```bash
docker build -t caiolucas12/nginx-proxy:latest .
docker login
docker push caiolucas12/nginx-proxy:latest
```
 
## Pré-requisitos
 
- [VirtualBox](https://www.virtualbox.org/)
- [Vagrant](https://www.vagrantup.com/)
- `rsync` (usado pelo Vagrant para sincronizar a pasta do projeto com a VM)
- Acesso à internet (download da box, dos pacotes e das imagens Docker)
 
## Como executar
 
```bash
git clone https://github.com/caiolucas12/docker_ASA.git
cd docker_ASA
vagrant up
```
 
Ao final do provisionamento, acesse no navegador:
 
**http://192.168.56.154:8080**
 
Deve aparecer a tela de instalação do WordPress.
 
## Verificação
 
```bash
vagrant ssh
sudo docker ps          # webproxy, webserver e database em execução
sudo docker volume ls   # volumes app e my
sudo docker network ls  # rede wordpress
```
 
## Comandos úteis
 
```bash
vagrant provision   # reexecuta o playbook Ansible
vagrant halt        # desliga a VM
vagrant destroy -f  # remove a VM
```
 
## Observações
 
- As credenciais do banco de dados no `docker-compose.yml` são valores de demonstração para fins acadêmicos.
- Os dados do WordPress e do MySQL ficam nos volumes `app` e `my`, que persistem enquanto a VM existir.
 
