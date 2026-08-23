FROM maven:3.9.11-eclipse-temurin-21 AS plugin-builder

WORKDIR /workspace

COPY pom.xml ./
RUN mvn --batch-mode dependency:go-offline

COPY src ./src
RUN mvn --batch-mode package

FROM quay.io/keycloak/keycloak:26.7.1 AS keycloak-builder

ENV KC_DB=postgres
ENV KC_FEATURES=identity-brokering-api:v2

COPY --from=plugin-builder \
    --chown=keycloak:keycloak \
    /workspace/target/keycloak-discord-1.3.2.jar \
    /opt/keycloak/providers/keycloak-discord.jar

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:26.7.1

COPY --from=keycloak-builder /opt/keycloak/ /opt/keycloak/

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start", "--optimized"]
