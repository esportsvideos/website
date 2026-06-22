FROM node:26.3-alpine3.24@sha256:a2dc166a387cc6ca1e62d0c8e265e49ca985d6e60abc9fe6e6c3d6ce8e63f606

WORKDIR /app

# pnpm installed globally as root (needs /usr/local write access)
RUN npm install -g pnpm@11.8

# run unprivileged; uid 1000 matches the host user so bind-mounted files stay owned by you
USER node

EXPOSE 3000

# deps are NOT baked here: `make install` runs `pnpm install` in the container,
# writing node_modules into the bind-mounted ./ (musl-correct, owned by node:node)
CMD ["pnpm", "dev", "--host", "0.0.0.0", "--port", "3000"]
