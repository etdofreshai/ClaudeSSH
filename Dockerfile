FROM node:22-bookworm

ARG SSH_PUBLIC_KEY=""
ARG NODE_PASSWORD=""

RUN apt-get update && apt-get install -y --no-install-recommends \
        openssh-server \
        sudo \
        ca-certificates \
        curl \
        git \
        less \
        nano \
        vim \
        ripgrep \
        jq \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd

RUN echo "node ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/node \
    && chmod 0440 /etc/sudoers.d/node

RUN npm install -g @anthropic-ai/claude-code

RUN sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?UsePAM.*/UsePAM yes/' /etc/ssh/sshd_config

RUN set -eux; \
    install -d -m 0700 -o node -g node /home/node/.ssh; \
    if [ -n "$SSH_PUBLIC_KEY" ]; then \
        echo "$SSH_PUBLIC_KEY" > /home/node/.ssh/authorized_keys; \
        chmod 0600 /home/node/.ssh/authorized_keys; \
        chown node:node /home/node/.ssh/authorized_keys; \
    fi; \
    if [ -n "$NODE_PASSWORD" ]; then \
        echo "node:$NODE_PASSWORD" | chpasswd; \
    else \
        passwd -d node || true; \
        passwd -l node; \
    fi

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 22

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D", "-e"]
