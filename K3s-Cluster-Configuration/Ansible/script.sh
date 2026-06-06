#!/bin/bash

# Public key file
PUB_KEY="$HOME/.ssh/id_rsa.pub"
PRIVATE_KEY="$HOME/.ssh/id_rsa"

# copy keys into .ssh if needed (only do this if you're placing them there manually)
cp ./id_rsa.pub "$PUB_KEY"
cp ./id_rsa "$PRIVATE_KEY"
chmod 777 "$PRIVATE_KEY"
chmod 600 "$PUB_KEY"

ssh-keygen -f "/home/vagrant/.ssh/known_hosts" -R "192.168.1.10"
ssh-keygen -f "/home/vagrant/.ssh/known_hosts" -R "192.168.1.11"
ssh-keygen -f "/home/vagrant/.ssh/known_hosts" -R "192.168.1.12"
# test all users 

# ansible all -m ping -u root

# test inventory.yml
ansible-inventory -i inventory.yml --list

ansible-playbook Ansible-K3s/roles/site.yml -i Ansible-K3s/inventory.yml

ansible-playbook Trivy/playbook.yml -i Ansible-K3s/inventory.yml
ansible-playbook clam/playbook.yml -i Ansible-K3s/inventory.yml
ansible-playbook ntp/playbook.yml -i Ansible-K3s/inventory.yml
ansible-playbook firewall/playbook.yml -i Ansible-K3s/inventory.yml
ansible-playbook software/playbook.yml -i Ansible-K3s/inventory.yml
