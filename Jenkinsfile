pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }

    // Follows docs/release/naming-standard.md (oan-helm):
    //   Image: <IMAGE_REGISTRY>/eoan/keycloak-themes/keycloak-<KEYCLOAK_VERSION>:<version>
    //   Tag:   <init.yaml version>-<branch>.<BUILD_NUMBER> (or explicit `version` param, e.g. 1.0.0 for release)
    parameters {
        string(
            name: 'version',
            defaultValue: '',
            trim: true,
            description: 'Optional full image tag override (e.g. 1.0.0 for release). Leave blank on branch/PR builds to use <init.yaml version>-<branch>.<BUILD_NUMBER>.'
        )
        booleanParam(
            name: 'allow_overwrite',
            defaultValue: false,
            description: 'Skip pre-push tag check. Note: ECR repositories created by this pipeline have IMMUTABLE tags enabled.'
        )
    }

    environment {
        AWS_REGION       = 'ap-south-1'
        AWS_ACCOUNT_ID   = '379220350808'
        IMAGE_REGISTRY   = '379220350808.dkr.ecr.ap-south-1.amazonaws.com'
        KEYCLOAK_VERSION = '24.0.5'
        ECR_REPO         = "eoan/keycloak-themes/keycloak-${KEYCLOAK_VERSION}"
    }

    stages {

        stage('Checkout & Validate') {
            steps {
                checkout scm
                script {
                    def overrideTag = (params.version ?: '').trim()
                    if (overrideTag) {
                        if (!(overrideTag ==~ /^[A-Za-z0-9_.-]+$/)) {
                            error("version must contain only [A-Za-z0-9_.-]; got '${overrideTag}'")
                        }
                        env.IMAGE_TAG = overrideTag
                    } else {
                        def initText = readFile('init.yaml')
                        def m = (initText =~ /(?m)^version:\s*["']?([0-9]+\.[0-9]+\.[0-9]+)["']?\s*(?:#.*)?$/)
                        if (!m.find()) {
                            error("Could not parse SemVer 'version' from init.yaml")
                        }
                        def baseVersion = m.group(1)
                        def branchSlug = (env.BRANCH_NAME ?: 'build')
                            .toLowerCase()
                            .replaceAll(/[^a-z0-9-]+/, '-')
                            .replaceAll(/^-+|-+$/, '')
                        if (!branchSlug) {
                            branchSlug = 'build'
                        }
                        env.IMAGE_TAG = "${baseVersion}-${branchSlug}.${env.BUILD_NUMBER}"
                    }

                    env.ALLOW_OVERWRITE = (params.allow_overwrite == true) ? 'true' : 'false'
                    env.FULL_IMAGE      = "${env.IMAGE_REGISTRY}/${env.ECR_REPO}:${env.IMAGE_TAG}"
                    env.GIT_COMMIT = sh(returnStdout: true, script: 'git rev-parse --verify HEAD').trim()
                    env.GIT_URL    = sh(returnStdout: true, script: 'git config --get remote.origin.url || true').trim()
                    echo "Building Keycloak image ${env.FULL_IMAGE} from commit ${env.GIT_COMMIT}"
                }
            }
        }

        stage('Prepare ECR & Check Tag') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-ecr-creds'
                ]]) {
                    sh '''#!/usr/bin/env bash
                        set -euo pipefail
                        aws ecr get-login-password --region "$AWS_REGION" \
                            | docker login --username AWS --password-stdin "$IMAGE_REGISTRY"

                        # ECR does not create a repository on push; apply eoan-standard settings on creation.
                        aws ecr describe-repositories --region "$AWS_REGION" --repository-names "$ECR_REPO" >/dev/null 2>&1 \
                            || aws ecr create-repository \
                                --region "$AWS_REGION" \
                                --repository-name "$ECR_REPO" \
                                --image-tag-mutability IMMUTABLE \
                                --image-scanning-configuration scanOnPush=true \
                                --encryption-configuration encryptionType=AES256 \
                                --tags Key=owner,Value=keycloak-themes Key=naming,Value=eoan-standard >/dev/null

                        # Never silently replace a published tag: deployments pin these for rollback.
                        if [ "${ALLOW_OVERWRITE:-false}" != "true" ]; then
                            if aws ecr describe-images \
                                --region "$AWS_REGION" \
                                --repository-name "$ECR_REPO" \
                                --image-ids imageTag="$IMAGE_TAG" >/dev/null 2>&1; then
                                echo "ERROR: ${FULL_IMAGE} already exists. Bump version in init.yaml or pass a new version." >&2
                                exit 1
                            fi
                        fi
                    '''
                }
            }
        }

        stage('Build image') {
            steps {
                sh '''#!/usr/bin/env bash
                    set -euo pipefail
                    DOCKER_BUILDKIT=1 docker build \
                        --label "org.opencontainers.image.source=${GIT_URL}" \
                        --label "org.opencontainers.image.revision=${GIT_COMMIT}" \
                        --label "org.opencontainers.image.version=${IMAGE_TAG}" \
                        -t "$FULL_IMAGE" \
                        .

                    # Verify all expected themes are baked into the image
                    docker run --rm --entrypoint /bin/sh "$FULL_IMAGE" -c '
                        for theme in g2p-advisor staff-portal agent-portal partner-portal openg2p-admin; do
                            test -d "/opt/bitnami/keycloak/themes/$theme" || { echo "Missing theme: $theme" >&2; exit 1; }
                        done
                    '
                '''
            }
        }

        stage('Push image') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-ecr-creds'
                ]]) {
                    sh '''#!/usr/bin/env bash
                        set -euo pipefail
                        aws ecr get-login-password --region "$AWS_REGION" \
                            | docker login --username AWS --password-stdin "$IMAGE_REGISTRY"

                        docker push "$FULL_IMAGE"
                        docker rmi "$FULL_IMAGE" || true
                        echo "Pushed ${FULL_IMAGE}"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo "Keycloak image published: ${env.FULL_IMAGE}"
        }
        failure {
            sh 'docker rmi "$FULL_IMAGE" >/dev/null 2>&1 || true'
            echo "Keycloak image build/publish failed for ${env.FULL_IMAGE ?: 'unknown'}."
        }
    }
}
