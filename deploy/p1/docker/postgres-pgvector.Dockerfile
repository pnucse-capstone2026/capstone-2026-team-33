# syntax=docker/dockerfile:1.10@sha256:865e5dd094beca432e8c0a1d5e1c465db5f998dca4e439981029b3b81fb39ed5

# pgvector와 시스템 패키지가 포함된 릴리스 이미지를 사용한다.
FROM pjjpjj111/mars-full:v1.0.22-postgres@sha256:96dcb26263e01b6a79abd5020373f90403d8fa2ee87017e3561eb42ec08f5345
USER 0:0

ARG SOURCE_REVISION=unknown
ARG RELEASE_VERSION=0.0.0

LABEL org.opencontainers.image.title="Capstone P1 PostgreSQL with pgvector" \
      org.opencontainers.image.description="PostgreSQL 16 runtime with the pinned pgvector extension for P1_OFFLINE_DEMO" \
      org.opencontainers.image.source="https://github.com/robinhood0107/Capstone-AI-Trading-Coach" \
      org.opencontainers.image.revision="${SOURCE_REVISION}" \
      org.opencontainers.image.version="${RELEASE_VERSION}" \
      org.opencontainers.image.licenses="PostgreSQL"

# 초기화 스크립트를 굽는다. 레포 없이 이미지만으로 뜨게 하는 것이 목적이다 -
# 이 둘은 첫 기동에서만 읽히는 정적 파일이라 바인드로 받을 이유가 없다.
COPY infra/init/01-extensions.sql /docker-entrypoint-initdb.d/01-extensions.sql
COPY infra/init/02-application-roles.sh /docker-entrypoint-initdb.d/02-application-roles.sh
COPY deploy/p1/docker/secret-entrypoint.sh /usr/local/bin/p1-secret-entrypoint
RUN chmod 0444 /docker-entrypoint-initdb.d/01-extensions.sql \
    && chmod 0555 /docker-entrypoint-initdb.d/02-application-roles.sh \
    && chmod 0555 /usr/local/bin/p1-secret-entrypoint
RUN rm -f /usr/local/bin/gosu

USER 70:70
