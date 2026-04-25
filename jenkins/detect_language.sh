#!/bin/bash

function is_Dockerfile() {
    if [ -f "Dockerfile" ]; then
        return 0
    fi
    return 1
}

project_namev1=$1
project_name=$(echo "$project_namev1" | tr '[:upper:]' '[:lower:]')
base_path=$2

function docker_build() {
    language_name=$1
    is_Dockerfile
    res=$?
    if [ $res -eq 0 ]; then
        sudo docker build -t $project_name .
    else
        sudo docker build -t $project_name -f $base_path/$language_name/Dockerfile.standalone .
    fi
    sudo docker tag $project_name localhost:5000/$project_name:latest
    sudo docker push localhost:5000/$project_name:latest
    if [ -f "whanos.yml" ]; then
        /generate_deploymentFile.sh ./whanos.yml "localhost:5000/$project_name:latest" $project_name
        kubectl apply -f "$project_name-deployment.yaml"
    fi
}

if [ -f "Makefile" ]; then
    echo "C"
    docker_build "c"
    exit 0
elif [ -f "app/pom.xml" ]; then
    echo "Java"
    docker_build "java"
    exit 0
elif [ -f "package.json" ]; then
    echo "Javascript"
    docker_build "javascript"
    exit 0
elif [ -f "requirements.txt" ]; then
    echo "Python"
    docker_build "python"
    exit 0
elif [ -f "app/main.bf" ]; then
    echo "Befung"
    docker_build "befung"
    exit 0
else
    echo -1
    exit 1
fi