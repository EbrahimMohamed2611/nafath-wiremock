#!/bin/bash

WIREMOCK_VERSION=3.13.1
WEBHOOKS_VERSION=1.0.0

java -cp "wiremock-standalone-$WIREMOCK_VERSION.jar"   com.github.tomakehurst.wiremock.standalone.WireMockServerRunner   --root-dir .   --port 8081   --extensions org.wiremock.webhooks.Webhooks
#java -cp "wiremock-standalone-$WIREMOCK_VERSION.jar:wiremock-webhooks-extension-$WEBHOOKS_VERSION.jar"   com.github.tomakehurst.wiremock.standalone.WireMockServerRunner   --root-dir .   --port 8081   --extensions org.wiremock.webhooks.Webhooks
