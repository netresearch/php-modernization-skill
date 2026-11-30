# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: Netresearch DTT GmbH
#
# Runtime for evals/run_agent_cases.py --sandbox docker: PHP, Composer, git
# and uv with Python for the skill's scripts and the checker. The claude
# binary is not part of the image; the runner mounts the host's binary
# read-only, so every arm runs the same Claude Code version as the host.
#
# The same image runs the egress proxy (tinyproxy): agents sit on an internal
# network whose only way out is that proxy, and it lets through the hosts in
# /etc/tinyproxy/allow only.
#
#   docker build -t php-modernization-evals -f evals/agent.Dockerfile evals
FROM php:8.6-cli@sha256:9bc69093cdff73d2dcf12bc34f4c308b8496a27dc3e6a4d0c332877289c6bf13

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates git python3 ripgrep tinyproxy unzip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2@sha256:5b2137f112f939a92788ceb5e55f54859d9dbf467a44037cf7760bdda949f365 /usr/bin/composer /usr/local/bin/composer
COPY --from=ghcr.io/astral-sh/uv:latest@sha256:a3ea1357342c1a4bf9a0c53a3deb1b55379aefa037338d8113d5771efa01774f /uv /uvx /usr/local/bin/

RUN printf '%s\n' '^api\.anthropic\.com$' > /etc/tinyproxy/allow \
    && printf '%s\n' \
        'Port 8888' \
        'Listen 0.0.0.0' \
        'Timeout 1800' \
        'MaxClients 50' \
        'LogLevel Connect' \
        'Filter "/etc/tinyproxy/allow"' \
        'FilterType ere' \
        'FilterURLs Off' \
        'FilterDefaultDeny Yes' \
        'ConnectPort 443' \
        > /etc/tinyproxy/eval.conf

ENV COMPOSER_NO_INTERACTION=1

# The runner passes --user with the host's uid for agents and the checker;
# this default covers the proxy and any container started without it.
RUN useradd --uid 10001 --create-home eval
USER eval
