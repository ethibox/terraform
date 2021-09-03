#!/bin/bash

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_SUSPEND=y

if [ -z "$1" ]; then
    echo -e "usage: $0 [MANAGER_INIT_PRIVATE_DNS]"
    exit 1
fi

MANAGER_INIT_PRIVATE_DNS=$1

export RCLONE_VERSION=v1.52.2
export RESTIC_VERSION=0.9.6

# Upgrade
apt update && apt upgrade -yq

# Install Ansible Playbook
apt install -yq python3-pip && pip3 install ansible awscli
ansible-pull -U https://github.com/ethibox/ethibox-playbook --connection=local -i localhost, playbook.yml

# Install Docker
apt update && apt install -yq docker.io
docker swarm init --advertise-addr ens2:2377

# Disable auto update
systemctl disable --now apt-daily.timer
systemctl disable --now apt-daily.service
systemctl disable --now apt-daily-upgrade.timer
systemctl disable --now apt-daily-upgrade.service

# Add LVM
apt install -yq lvm2
systemctl enable --now lvm2-lvmetad.socket
pvcreate /dev/sda
vgcreate lvm /dev/sda
lvcreate -l 100%FREE -n storage lvm
mkfs -t ext4 /dev/lvm/storage
echo "/dev/mapper/lvm-storage /mnt ext4 rw,relatime 0 0" >> /etc/fstab
sed -i -e 's/use_lvmetad = 1/use_lvmetad = 0/g' /etc/lvm/lvm.conf
mount -a

# Docker auto volumes
wget -O /lib/systemd/system/docker-volume.service https://raw.githubusercontent.com/ethibox/stacks/master/docker-volume.service
systemctl enable --now docker-volume

# Install Glusterfs
mkdir -p /mnt/glusterfs /mnt/data
echo "127.0.0.1 $MANAGER_INIT_PRIVATE_DNS" >> /etc/hosts
apt install -yq glusterfs-server
systemctl enable --now glusterd
gluster peer probe "$MANAGER_INIT_PRIVATE_DNS"
gluster volume create vol01 transport tcp "$MANAGER_INIT_PRIVATE_DNS:/mnt/glusterfs" force
gluster volume start vol01
echo "$MANAGER_INIT_PRIVATE_DNS:/vol01 /mnt/data glusterfs defaults,_netdev 0 0" >> /etc/fstab
mount -a

# Install restic
wget https://github.com/restic/restic/releases/download/v$RESTIC_VERSION/restic_${RESTIC_VERSION}_linux_amd64.bz2
bzip2 -d restic_${RESTIC_VERSION}_linux_amd64.bz2
mv restic_${RESTIC_VERSION}_linux_amd64 /bin/restic
chmod +x /bin/restic

# Install rclone
apt install unzip
wget https://github.com/rclone/rclone/releases/download/${RCLONE_VERSION}/rclone-${RCLONE_VERSION}-linux-amd64.zip
unzip rclone-${RCLONE_VERSION}-linux-amd64.zip
mv rclone-${RCLONE_VERSION}-linux-amd64/rclone /bin/rclone
chmod +x /bin/rclone
rm -rf rclone-${RCLONE_VERSION}-linux-amd64 rclone-${RCLONE_VERSION}-linux-amd64.zip

# Deploy traefik
docker network create --driver=overlay --subnet=10.10.0.0/16 traefik-net
VOLUME_PATH="/mnt/data/traefik/" MODE=global docker stack deploy -c <(curl -so - https://raw.githubusercontent.com/ethibox/awesome-stacks/master/stacks/traefik.yml) traefik
