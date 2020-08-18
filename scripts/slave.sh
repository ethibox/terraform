#!/bin/bash

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_SUSPEND=y

if [[ -z "$1" || -z "$2" || -z "$3" ]]; then
    echo -e "usage: $0 [MANAGER_INIT_PRIVATE_DNS] [MANAGER_INIT_PRIVATE_IP] [SWARM_TOKEN]"
    exit 1
fi

MANAGER_INIT_PRIVATE_DNS=$1
MANAGER_INIT_PRIVATE_IP=$2
SWARM_TOKEN=$3

# Upgrade
apt update && apt upgrade -yq

# Install Ansible Playbook
apt install -yq python3-pip && pip3 install ansible
ansible-pull -U https://github.com/ethibox/ethibox-playbook --connection=local -i localhost, playbook.yml

# Disable auto update
systemctl disable --now apt-daily.timer
systemctl disable --now apt-daily.service
systemctl disable --now apt-daily-upgrade.timer
systemctl disable --now apt-daily-upgrade.service

# Install docker
apt update && apt install -yq docker.io
echo "$MANAGER_INIT_PRIVATE_IP $MANAGER_INIT_PRIVATE_DNS" >> /etc/hosts
docker swarm join "$MANAGER_INIT_PRIVATE_DNS:2377" --token "$SWARM_TOKEN"

# Docker auto volumes
wget -O /lib/systemd/system/docker-volume.service https://raw.githubusercontent.com/ethibox/stacks/master/docker-volume.service
systemctl enable --now docker-volume

# Install Glusterfs
mkdir /mnt/data
apt install -yq glusterfs-client
echo "$MANAGER_INIT_PRIVATE_DNS:/vol01 /mnt/data glusterfs defaults,_netdev 0 0" >> /etc/fstab
mount -a
sed -i '$ d' /etc/hosts
