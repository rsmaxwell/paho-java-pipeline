# paho-java-pipeline

Independent Jenkins multibranch pipeline for Eclipse Paho Java, initially supporting 0072-DEF. Uses a Kubernetes pod with Maven 3.9.13 / Temurin 8 for compilation and Maven 3.9.13 / Temurin 21 for artifact inspection. The original source controls Tycho and other plugin versions. Image tags select JDK major and Maven patch, not immutable digests; record actual image IDs after the first successful run and pin them before claiming reproducibility.

Default source is the official public Eclipse Paho repository at commit 570ed6eeaba81b0865821fed6de0d36142fedfde (v1.2.5). PAHO_REVISION is a GitSCM branch specifier, tag (use refs/tags/v1.2.5) or SHA. Builds package only; no install, deploy, credentials or production broker. Maven home is per workspace/pod. The first build is an experiment; historical Tycho compatibility is not yet verified. Java 21 stage checks checksums and class presence, not runtime behaviour. Regression harness and Mosquitto sidecar deferred.

Configure Jenkins as a multibranch pipeline named paho-java-pipeline, Git source https://github.com/rsmaxwell/paho-java-pipeline.git, script path Jenkinsfile. Use main initially. Archive evidence and artifacts even on failed builds when present. Keep job definition in the separate Playbooks repo.
