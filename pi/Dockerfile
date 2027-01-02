FROM ubuntu:latest
RUN apt-get update && apt-get install -y --no-install-recommends bash ca-certificates curl git jq libatomic1 sudo && rm -rf /var/lib/apt/lists/*
RUN echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers
USER ubuntu
ENV PATH="/home/ubuntu/.local/bin:/home/ubuntu/.local/sbin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/sbin:/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin"
RUN NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
RUN echo y | brew install fd ripgrep && brew cleanup
RUN curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/$(curl -fsSL "https://api.github.com/repos/nvm-sh/nvm/releases/latest" | jq -r '.tag_name')/install.sh | bash
RUN NVM_DIR="$HOME/.nvm" && \. "$NVM_DIR/nvm.sh" && nvm install --lts
RUN NVM_DIR="$HOME/.nvm" && \. "$NVM_DIR/nvm.sh" && npm install -g --ignore-scripts @earendil-works/pi-coding-agent
RUN NVM_DIR="$HOME/.nvm" && \. "$NVM_DIR/nvm.sh" && pi install npm:@danielmeneses/pi-llama-swap
WORKDIR /workspace
COPY entrypoint.sh /usr/local/bin/
ENTRYPOINT ["entrypoint.sh"]
CMD ["pi"]
