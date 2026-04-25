FROM jenkins/jenkins:lts-alpine

USER root

RUN apk add --update --no-cache docker ansible shadow sudo kubectl

RUN echo -e "jenkins\njenkins" | passwd jenkins

RUN echo "jenkins ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN groupmod -g 1001 docker

RUN addgroup jenkins docker

RUN jenkins-plugin-cli --plugins \
    configuration-as-code \
    docker-build-publish \
    credentials-binding \
    cloudbees-folder \
    docker-commons \
    material-theme \
    theme-manager \
    docker-plugin \
    role-strategy \
    credentials \
    job-dsl \
    git