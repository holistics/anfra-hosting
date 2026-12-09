FROM ghcr.io/holistics/anfra-hosting:0.25.0
COPY --chown=anfra:anfra . /repo
