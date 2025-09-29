FROM n8nio/n8n:latest

# Switch to root to install packages
USER root

# Install additional dependencies
RUN apk update && apk add --no-cache \
    grep \
    curl \
    && rm -rf /var/cache/apk/*

# Set working directory
WORKDIR /home/node

# Copy the entry script
COPY --chown=node:node entry.sh /home/node/entry.sh
RUN chmod 755 /home/node/entry.sh

# Ensure the .n8n directory exists with proper permissions
RUN mkdir -p /home/node/.n8n && chown -R node:node /home/node/.n8n

# Switch back to node user (n8n default)
USER node

# Expose the n8n port
EXPOSE 5678

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s \
  CMD curl -f http://localhost:5678/healthz || exit 1

ENTRYPOINT ["/home/node/entry.sh"]
CMD ["start"]