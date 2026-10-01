FROM ghcr.io/mhsanaei/3x-ui:latest

# Environment defaults for cloud container runners
ENV XUI_ENABLE_FAIL2BAN=false \
    XUI_IN_DOCKER=true \
    XUI_MAIN_FOLDER=/app

WORKDIR /app

# Copy custom entrypoint script and ensure Unix line endings
COPY entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh

# Expose default panel port (overridden at runtime by Railway's $PORT)
EXPOSE 2053

ENTRYPOINT ["/entrypoint.sh"]
