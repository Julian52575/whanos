#!/bin/bash

set -e
set -u
set -o pipefail

echo "Deploying Kubernetes cluster using Kubespray"

DEFAULT_CONFIG_FILE="hosts.yaml"
CONFIG_FILE=""
USER="root"
BECOME_USER="root"

function cleanup {
  echo "Cleaning up"
  if [[ -d kubespray ]]; then
    rm -rf kubespray
  fi
  if [[ -d kubespray-venv ]]; then
    deactivate
    rm -rf kubespray-venv
  fi
}

echo "Cloning Kubespray repository"
if ! git clone https://github.com/kubernetes-sigs/kubespray.git; then
  echo "Échec du clonage de Kubespray. Veuillez vérifier votre connexion internet." >&2
  exit 1
fi

echo "Checking out Kubespray version 2.26.0"
cd kubespray
git checkout v2.26.0
cd ..

echo "Installing system dependencies"
sudo apt-get update

sudo apt-get install -y python3-pip python3-venv git

echo "Creating virtual environment for Kubespray"
python3 -m venv kubespray-venv

echo "Activating virtual environment"
source kubespray-venv/bin/activate

echo "Installing Python dependencies for Kubespray"
if ! pip install -r kubespray/requirements.txt; then
  echo "Échec de l'installation des dépendances Python." >&2
  cleanup
  exit 1
fi

echo "Did you have an inventory file to use? (yes/no)"
read USE_INVENTORY
if [[ ${USE_INVENTORY} == "yes" ]]; then
  echo "Enter the path to the inventory file:"
  read CONFIG_FILE
  if [[ ! -f ${CONFIG_FILE} ]]; then
    echo "Le fichier d'inventaire spécifié n'existe pas. Annulation." >&2
    cleanup
    exit 1
  fi
else
    echo "Enter the IP addresses of all nodes separated by space (e.g., 192.168.1.1 192.168.1.2):"
    read -a IPS

    if [[ ${#IPS[@]} -eq 0 ]]; then
      echo "Aucune adresse IP n'a été fournie. Annulation." >&2
      cleanup
      exit 1
    fi

    echo "Installing dependencies for inventory builder"
    if ! pip install -r kubespray/contrib/inventory_builder/requirements.txt; then
      echo "Échec de l'installation des dépendances pour le générateur d'inventaire." >&2
      cleanup
      exit 1
    fi

    echo "Generating inventory file"
    CONFIG_FILE=$DEFAULT_CONFIG_FILE
    CONFIG_FILE=$DEFAULT_CONFIG_FILE python3 kubespray/contrib/inventory_builder/inventory.py ${IPS[@]}
fi

echo "Enter the username to use for SSH connections (Leave empty for default user 'root'):"
read ENTER_USER

echo "Enter the user to use for privilege escalation (Leave empty for default user 'root'):"
read ENTER_BECOME_USER

if [[ -n $ENTER_USER ]]; then
  USER=$ENTER_USER
fi

if [[ -n $ENTER_BECOME_USER ]]; then
  BECOME_USER=$ENTER_BECOME_USER
fi

echo "Moving in the Kubespray directory"
cd kubespray

echo "Deploying Kubernetes cluster with Ansible"
if ! ansible-playbook -i ../$CONFIG_FILE -e @../config.yml --user=$USER --become --become-user=$BECOME_USER cluster.yml; then
    echo "Échec du déploiement du cluster Kubernetes." >&2
    cd ..
    cleanup
    exit 1
fi

echo "Cluster deployed successfully!"
echo "Leaving the Kubespray directory"
cd ..

echo "Deploying jenkins"
if ! ansible-playbook -i ./$CONFIG_FILE --user=$USER deploy-jenkins.yml; then
    echo "Échec du déploiement du cluster Kubernetes." >&2
    cleanup
    exit 1
fi

echo "Cleaning up temporary files"
cleanup

echo "Cleanup complete. Kubernetes cluster is ready."
