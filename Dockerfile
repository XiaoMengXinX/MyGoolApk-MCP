FROM scratch AS dirs
WORKDIR /data

FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5
ARG TARGETARCH
LABEL org.opencontainers.image.source="https://github.com/XiaoMengXinX/MyGoolApk-MCP"
COPY --from=dirs --chown=65532:65532 /data /data
COPY mygoolapk-mcp-linux-${TARGETARCH} /mygoolapk-mcp
EXPOSE 18765
ENTRYPOINT ["/mygoolapk-mcp"]
CMD ["-data", "/data", "-http", "0.0.0.0:18765"]
