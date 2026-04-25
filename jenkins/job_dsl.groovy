folder("/Whanos base images") {
    description("Folder for Whanos base images.")
}

folder("/Projects") {
    description("Folder for projects.")
}

freeStyleJob("Whanos base images/Build all base images") {
    description("Builds all Whanos base images.")
}

freeStyleJob("Whanos base images/whanos-befunge") {
    description("Builds the Whanos base image for befunge.")
    triggers {
        upstream('Whanos base images/Build all base images')
    }
    steps {
        shell('docker build -t whanos-befunge -f /images/befunge/Dockerfile.base .')
        shell('docker tag whanos-befunge localhost:5000/whanos-befunge')
        shell('docker push localhost:5000/whanos-befunge')
    }
}

freeStyleJob("Whanos base images/whanos-c") {
    description("Builds the Whanos base image for C.")
    triggers {
        upstream('Whanos base images/Build all base images')
    }
    steps {
        shell('docker build -t whanos-c -f /images/c/Dockerfile.base .')
        shell('docker tag whanos-c localhost:5000/whanos-c')
        shell('docker push localhost:5000/whanos-c')
    }
}

freeStyleJob("Whanos base images/whanos-java") {
    description("Builds the Whanos base image for java.")
    triggers {
        upstream('Whanos base images/Build all base images')
    }
    steps {
        shell('docker build -t whanos-java -f /images/java/Dockerfile.base .')
        shell('docker tag whanos-java localhost:5000/whanos-java')
        shell('docker push localhost:5000/whanos-java')
    }
}

freeStyleJob("Whanos base images/whanos-javascript") {
    description("Builds the Whanos base image for javascript.")
    triggers {
        upstream('Whanos base images/Build all base images')
    }
    steps {
        shell('docker build -t whanos-javascript -f /images/javascript/Dockerfile.base .')
        shell('docker tag whanos-javascript localhost:5000/whanos-javascript')
        shell('docker push localhost:5000/whanos-javascript')
    }
}

freeStyleJob("Whanos base images/whanos-python") {
    description("Builds the Whanos base image for python.")
    triggers {
        upstream('Whanos base images/Build all base images')
    }
    steps {
        shell('docker build -t whanos-python -f /images/python/Dockerfile.base .')
        shell('docker tag whanos-python localhost:5000/whanos-python')
        shell('docker push localhost:5000/whanos-python')
    }
}

freeStyleJob('link-project') {
    parameters {
        stringParam('GITHUB_NAME', null, 'Repository SSH link (ex: git@github.com:user/repo.git)')
        stringParam('DISPLAY_NAME', null, "Display name for the job")
        credentialsParam('GITHUB_CREDENTIALS') {
            description('Select your SSH credentials')
            required(false)
        }
    }
    steps {
        dsl {
            text('''job("Projects/$DISPLAY_NAME") {
                triggers {
                    scm('* * * * *')
                }
                scm {
                    git {
                        remote {
                            url("$GITHUB_NAME")
                            credentials("$GITHUB_CREDENTIALS")
                        }
                        branches('**')
                    }
                }
                wrappers {
                    preBuildCleanup()
                }
                steps {
                    shell("/detect_language.sh $DISPLAY_NAME /images")
                }
            }
            '''.stripIndent())
        }
    }
}

