# syntax=docker/dockerfile:1
FROM --platform=linux/amd64 debian:11.4-slim@sha256:f21a32253b030826c59cd71de36996e2fd6d820d47f40a6fc1b30d64db677837 AS build
ARG SOURCE_COMMIT=293d5a013a8ff70f81853628e70ec3fc5a77bc0f
ARG SOURCE_ARCHIVE_SHA256=ba5872ef449df30ce2e75e66bac61b83809aa79729d99938496fdd28dcefa3c4
ARG MAKE_JOBS=2
ENV DEBIAN_FRONTEND=noninteractive
RUN echo 'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/20220628T000000Z bullseye main' > /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --allow-downgrades --no-install-recommends ca-certificates curl binutils build-essential libtool autotools-dev automake pkg-config bsdmainutils python3 libtirpc3=1.3.1-1 libssl1.1=1.1.1n-0+deb11u1 libssl-dev=1.1.1n-0+deb11u1 libevent-dev libboost-system-dev libboost-filesystem-dev libboost-chrono-dev libboost-test-dev libboost-program-options-dev libboost-thread-dev libdb++-dev \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp
RUN curl --fail --show-error --location --retry 3 https://codeload.github.com/arqop/Auroracoin/tar.gz/$SOURCE_COMMIT -o source.tar.gz \
 && echo "$SOURCE_ARCHIVE_SHA256  source.tar.gz" | sha256sum --check --strict \
 && mkdir source && tar -xzf source.tar.gz -C source --strip-components=1
WORKDIR /tmp/source
RUN ./autogen.sh && ./configure --without-gui --disable-tests --disable-bench --without-miniupnpc --disable-zmq \
 && make -j$MAKE_JOBS && strip --strip-unneeded src/auroracoind src/auroracoin-cli \
 && install -d /out/bin && install -m 0755 src/auroracoind src/auroracoin-cli /out/bin/
FROM --platform=linux/amd64 debian:11.4-slim@sha256:f21a32253b030826c59cd71de36996e2fd6d820d47f40a6fc1b30d64db677837
ARG SOURCE_COMMIT=293d5a013a8ff70f81853628e70ec3fc5a77bc0f
ARG AURORACOIN_VERSION=2022.06.1.0-g293d5a013a8ff70f81853628e70ec3fc5a77bc0f
LABEL org.opencontainers.image.title="Auroracoin daemon" org.opencontainers.image.source="https://github.com/arqop/docker-auroracoin" org.opencontainers.image.revision="$SOURCE_COMMIT" org.opencontainers.image.version="$AURORACOIN_VERSION"
ENV DEBIAN_FRONTEND=noninteractive HOME=/home/auroracoin
RUN echo 'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/20220628T000000Z bullseye main' > /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --allow-downgrades --no-install-recommends ca-certificates libssl1.1 libdb5.3++ libevent-2.1-7 libevent-pthreads-2.1-7 libboost-system1.74.0 libboost-filesystem1.74.0 libboost-thread1.74.0 libboost-program-options1.74.0 libboost-chrono1.74.0 \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --system --gid 10001 auroracoin \
 && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/auroracoin --shell /usr/sbin/nologin auroracoin \
 && install -d -o 10001 -g 10001 /home/auroracoin/.auroracoin /usr/share/doc/auroracoin
COPY --from=build /out/bin/ /usr/local/bin/
COPY --from=build /tmp/source/COPYING /usr/share/doc/auroracoin/COPYING
RUN ldd /usr/local/bin/auroracoind > /tmp/daemon-ldd \
 && ldd /usr/local/bin/auroracoin-cli > /tmp/cli-ldd \
 && cat /tmp/daemon-ldd /tmp/cli-ldd \
 && ! grep -F 'not found' /tmp/daemon-ldd /tmp/cli-ldd \
 && /usr/local/bin/auroracoind --version 2>&1 | grep -F "$AURORACOIN_VERSION" \
 && rm /tmp/daemon-ldd /tmp/cli-ldd
WORKDIR /home/auroracoin
USER 10001:10001
VOLUME ["/home/auroracoin/.auroracoin"]
EXPOSE 12340/tcp
ENTRYPOINT ["auroracoind"]
