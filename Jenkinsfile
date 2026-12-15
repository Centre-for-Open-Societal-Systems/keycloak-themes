pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }

    // Manual/parameterized build (mirrors .github/workflows/build-publish.yml):
    // Bitnami Keycloak base with OpenG2P themes baked in, rebuilt only when a theme changes,
    // tagged with a hand-chosen `g2pN` suffix -> <IMAGE_REGISTRY>/<ECR_REPO>:<BASE_TAG>-<g2p_version>.
    parameters {
        string(
            name: 'g2p_version',
            defaultValue: '',
            trim: true,
            description: 'OpenG2P tag suffix, as g2pN (e.g. g2p2). Published image is <BASE_TAG>-<g2p_version>. Pick the next unused number: existing tags are rollback points and are never overwritten.'
        )
        booleanParam(
            name: 'allow_overwrite',
            defaultValue: false,
            description: 'Replace the tag if it already exists in ECR. Leave off unless deliberately rebuilding a published tag.'
        )
    }

    environment {
        AWS_REGION     = 'ap-south-1'
        AWS_ACCOUNT_ID = '379220350808'
        IMAGE_REGISTRY = '379220350808.dkr.ecr.ap-south-1.amazonaws.com'
        ECR_REPO       = 'eoan/keycloak-themes/keycloak'
        BASE_TAG       = '24.0.5-debian-12-r1'
    }

    stages {

        stage('Checkout & Validate') {
            steps {
                checkout scm
                script {
                    def v = (params.g2p_version ?: '').trim()
                    if (!(v ==~ /^g2p[0-9]+$/)) {
                        error("g2p_version must match 'g2pN' (e.g. g2p1, g2p2); got '${v}'")
                    }
                    env.IMAGE_TAG  = "${env.BASE_TAG}-${v}"
                    env.FULL_IMAGE = "${env.IMAGE_REGISTRY}/${env.ECR_REPO}:${env.IMAGE_TAG}"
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

                        # ECR does not create a repository on push.
                        aws ecr describe-repositories --region "$AWS_REGION" --repository-names "$ECR_REPO" >/dev/null 2>&1 \
                            || aws ecr create-repository --region "$AWS_REGION" --repository-name "$ECR_REPO" >/dev/null

                        # Never silently replace a published tag: deployments pin these for rollback.
                        if [ "${allow_overwrite}" != "true" ]; then
                            if aws ecr describe-images \
                                --region "$AWS_REGION" \
                                --repository-name "$ECR_REPO" \
                                --image-ids imageTag="$IMAGE_TAG" >/dev/null 2>&1; then
                                echo "ERROR: ${FULL_IMAGE} already exists. Tags are immutable rollback points -- pick the next g2pN, or re-run with allow_overwrite=true." >&2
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
