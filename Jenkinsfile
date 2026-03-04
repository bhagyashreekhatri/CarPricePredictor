pipeline {
  agent any

  environment {
    LANG   = 'en_US.UTF-8'
    LC_ALL = 'en_US.UTF-8'

    SCHEME  = 'CarPricePrediction'
    PROJECT = 'CarPricePrediction.xcodeproj'

    // leave empty → Fastlane auto-picks an available simulator
    TEST_DEVICE = ''
    TEST_OS     = ''

    RUN_TESTS = '0'
  }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Bundle Install') {
      steps {
        sh 'bundle install --path vendor/bundle'
      }
    }

    stage('Fastlane CI (Sim Build)') {
      steps {
        sh 'bundle exec fastlane ios ci'
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'fastlane/test_output/**/*', allowEmptyArchive: true
      junit allowEmptyResults: true, testResults: 'fastlane/test_output/*.xml'
    }
  }
}