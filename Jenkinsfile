pipeline {
  agent {
    kubernetes {
      yamlFile 'KubernetesPod.yaml'
      defaultContainer 'maven8'
    }
  }
  options {
    skipDefaultCheckout(true)
    disableConcurrentBuilds()
    timestamps()
    timeout(time: 30, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '20', artifactNumToKeepStr: '10'))
  }
  parameters {
    string(name: 'PAHO_REVISION', defaultValue: '570ed6eeaba81b0865821fed6de0d36142fedfde', description: 'Upstream tag, branch or full commit SHA (initial default: v1.2.5)')
    string(name: 'MAVEN_EXTRA_ARGS', defaultValue: '', description: 'Extra Maven arguments (e.g. -Dmaven.javadoc.skip=true for master, whose pom hard-codes /usr/bin/javadoc)')
  }
  stages {
    stage('Checkout') {
      steps {
        deleteDir()
        checkout scm
        dir('project') {
          checkout([$class: 'GitSCM', branches: [[name: params.PAHO_REVISION]],
            userRemoteConfigs: [[url: 'https://github.com/eclipse-paho/paho.mqtt.java.git']],
            extensions: []])
        }
      }
    }
    stage('Build MQTT v5') {
      steps {
        container('maven8') {
          sh 'bash scripts/build.sh'
        }
      }
    }
    stage('Java 21 verification') {
      steps {
        container('maven21') {
          sh 'bash scripts/verify.sh'
        }
      }
    }
  }
  post {
    always {
      archiveArtifacts artifacts: 'evidence/**,artifacts/**', allowEmptyArchive: true, fingerprint: true
    }
  }
}
