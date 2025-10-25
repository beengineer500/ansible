#!/bin/bash

set -eoux pipefail

echo "1) Make ansible-directory structure!"

mkdir -p ./inventory
mkdir -p ./group_vars
mkdir -p ./roles
mkdir -p ./playbooks

echo "result 1) Complete!"
echo

echo "2) Make ansble-config-files"
cat <<EOF> inventory/hosts.ini
# k8s-master-nodes
[master]
master1 ansibe_host=192.168.0.71 ansible_user=root
master2 ansibe_host=192.168.0.72 ansible_user=root
master3 ansibe_host=192.168.0.73 ansible_user=root

# k8s-worker-nodes
[worker]
worker1 ansibe_host=192.168.0.78 ansible_user=root
worker2 ansibe_host=192.168.0.130 ansible_user=root
gpu-worker1 ansibe_host=192.168.0.77 ansible_user=root

# LoadBalancer
[lb]
lb1 ansible_host=192.1689.0.69 ansible_user=root

# Define Group
[kubeadm-cluster:children]
master
worker

# Set global-vars to All hosts
[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

echo "result 2) Complete!"
echo

echo "3) Make ansible-group-vars"
cat <<EOF> group_vars/all.yaml
# Kubernetes version
kubernetes_version: "1.31.6"

# Container Runtime
container_runtime: containerd

# Kubernetes NW Config
# 파드 네트워크는 호스트 네트워크 대역과 겹치면 안된다.
pod_network_cidr: "192.168.160.0/24"
service_cidr: "10.96.0.0/12"

# CNI plugin
network_plugin: calico

# Set LoadBalanver Config
# used by flag-value '--control-plane-endpoint'
control_plane_endpoint: "192.168.0.96:6443"

# kube-apiserver advertise address
apiserver_advertise_address: "192.168.0.71"

# kubeconfig path
kubeconfig_path: "{{ ansible_env.HOME}}/.kube.config"

# RHEL configure
selinux_state: permissive # enforcing, permissive, disabled
firewalld_enabled: false
EOF

echo "result 3) Complete!"