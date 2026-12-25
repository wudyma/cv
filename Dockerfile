FROM ghcr.io/astral-sh/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f AS uv
FROM texlive/texlive:latest@sha256:e8148b126545105c4aeeaa212f8a7bd02d05b500351372881055e1e59ae67d33 AS cv

COPY --from=uv /uv /usr/local/bin/uv

# Freeze added packages and their dependencies as well as the TeX Live image.
# Keep signature verification enabled; archived Release files have expired dates.
RUN rm -f /etc/apt/sources.list /etc/apt/sources.list.d/* \
    && printf '%s\n' \
        'deb [check-valid-until=no] https://snapshot.debian.org/archive/debian/20261020T000000Z/ forky main' \
        > /etc/apt/sources.list.d/snapshot.list \
    && apt-get -o Acquire::Retries=3 update --error-on=any \
    && apt-get -o Acquire::Retries=3 install --yes --no-install-recommends \
        fontconfig \
        fonts-noto-cjk \
        ghostscript \
        imagemagick \
        make \
        poppler-utils \
        python3 \
    && rm -rf /var/lib/apt/lists/*

# Keep font and TeX caches writable when running with the host user's UID.
ENV TEXMFCACHE=/tmp/texmf-var \
    TEXMFVAR=/tmp/texmf-var \
    TEXMFCONFIG=/tmp/texmf-config \
    XDG_CACHE_HOME=/tmp/.cache \
    UV_PYTHON_DOWNLOADS=never

WORKDIR /doc
CMD ["make"]

# The editor uses the same compiler, fonts and verification tools as CI.
FROM rust:latest AS editor-tools
RUN apt-get update && apt-get install --yes --no-install-recommends cmake \
    && cargo install tex-fmt starship

FROM cv AS development
RUN apt-get update && apt-get install --yes --no-install-recommends openssh-client \
    && rm -rf /var/lib/apt/lists/*
COPY --from=editor-tools /usr/local/cargo/bin/tex-fmt \
    /usr/local/cargo/bin/starship /usr/local/bin/
RUN echo 'eval "$(starship init bash)"' >> ~/.bashrc

# Keep the default image small and independent of the editor toolchain.
FROM cv AS release
