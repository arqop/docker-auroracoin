# Auroracoin daemon image

[![Image build](https://github.com/arqop/docker-auroracoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-auroracoin/actions/workflows/publish.yml)

Independent image repository for upstream Auroracoin. Source fork: https://github.com/arqop/Auroracoin. Pinned source commit: 293d5a013a8ff70f81853628e70ec3fc5a77bc0f. The codeload archive SHA-256 is ba5872ef449df30ce2e75e66bac61b83809aa79729d99938496fdd28dcefa3c4. Runtime version: 2022.06.1.0-g293d5a013a8ff70f81853628e70ec3fc5a77bc0f (the codeload build embeds the full pinned commit). amd64 build uses a pinned Debian 11.4 image and dated Bullseye package snapshot.

The daemon runs directly as UID/GID 10001 with a real /home/auroracoin. Mount persistent data containing auroracoin.conf at /home/auroracoin/.auroracoin. The Compose example publishes default P2P TCP 12340 only; RPC TCP 12341 is not published. Configure private RPC credentials in the mounted file; this image does not generate credentials or include chain data.

GitHub Actions publishes versioned tags. Docker materials use MIT; licenses/upstream-COPYING retains the upstream source license.
