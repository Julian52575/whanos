#!/bin/bash

# Vérification des arguments
if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <fichier_config.yaml>"
    exit 1
fi

# Fichier d'entrée (YAML simplifié)
input_yaml=$1
image_name=$2
app_name=$3
# Fichier de sortie (YAML Kubernetes)
output_file="$app_name-deployment.yaml"


# Vérification que le fichier d'entrée existe
if [ ! -f "$input_yaml" ]; then
    echo "Erreur : le fichier $input_yaml n'existe pas."
    exit 1
fi

# Lecture des paramètres depuis le fichier d'entrée
replicas=$(awk '/replicas:/ {print $2}' "$input_yaml" | tr -d '\r')
limit_memory=$(awk '/limits:/ {getline; print $2}' "$input_yaml" | tr -d '\r')
request_memory=$(awk '/requests:/ {getline; print $2}' "$input_yaml" | tr -d '\r')
container_port=$(awk '/ports:/ {print $2}' "$input_yaml" | tr -d '\r')

# Vérification que les valeurs ne sont pas vides
if [ -z "$replicas" ] || [ -z "$limit_memory" ] || [ -z "$request_memory" ] || [ -z "$container_port" ] || [ -z "$image_name" ]; then
    echo "Erreur : certains paramètres n'ont pas été correctement extraits du fichier d'entrée."
    exit 1
fi

# Ajout du suffixe "Mi" pour la mémoire si nécessaire
limit_memory="${limit_memory}"
request_memory="${request_memory}"

# Génération du fichier YAML pour Kubernetes
cat <<EOF > $output_file
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $app_name
  labels:
    app: $app_name
spec:
  replicas: $replicas
  selector:
    matchLabels:
      app: $app_name
  template:
    metadata:
      labels:
        app: $app_name
    spec:
      containers:
      - name: $app_name-container
        image: $image_name
        ports:
        - containerPort: $container_port
        resources:
          limits:
            memory: "$limit_memory"
          requests:
            memory: "$request_memory"
---
apiVersion: v1
kind: Service
metadata:
  name: $app_name-service
spec:
  selector:
    app: $app_name
  type: LoadBalancer
  ports:
  - protocol: TCP
    port: 80
    targetPort: $container_port
EOF

echo "Fichier $output_file généré avec succès."
