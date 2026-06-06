#!/bin/bash

# Run the Ansible playbook (optional, comment if already done)
ansible-playbook playbook.yml -i ../Ansible-K3s/inventory.yml

python3 python.py