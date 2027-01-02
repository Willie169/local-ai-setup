FROM ubuntu:latest
RUN apt-get update && apt-get install -y --no-install-recommends bash ca-certificates curl git jq libatomic1 && rm -rf /var/lib/apt/lists/*
USER ubuntu
RUN curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/$(curl -fsSL "https://api.github.com/repos/nvm-sh/nvm/releases/latest" | jq -r '.tag_name')/install.sh | bash
RUN NVM_DIR="$HOME/.nvm" && \. "$NVM_DIR/nvm.sh" && nvm install --lts
RUN NVM_DIR="$HOME/.nvm" && \. "$NVM_DIR/nvm.sh" && npm install -g --ignore-scripts @earendil-works/pi-coding-agent
WORKDIR /workspace
COPY entrypoint.sh /usr/local/bin/
ENTRYPOINT ["entrypoint.sh"]
CMD ["pi"]
