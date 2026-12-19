FROM --platform=$BUILDPLATFORM python:3.14-alpine AS sdk
COPY requirements.txt /
RUN pip install --no-cache-dir --no-deps --only-binary=:all: --require-hashes --target /sdk -r /requirements.txt
FROM python:3.14-alpine
RUN apk upgrade --no-cache && rm -rf /usr/local/lib/python3.14/site-packages/pip* /usr/local/lib/python3.14/ensurepip /usr/local/bin/pip*
LABEL org.opencontainers.image.source="https://github.com/ecabpro-sudo/cormak-3d-docker" \
      org.opencontainers.image.url="https://cormak.app/" \
      org.opencontainers.image.documentation="https://cormak.app/api/docs" \
      org.opencontainers.image.title="Cormak AI 3D Model Generation Toolkit"
WORKDIR /tool
COPY --from=sdk /sdk/ ./
COPY cli.py .
USER 65532:65532
ENTRYPOINT ["python","-B","/tool/cli.py"]
CMD ["--help"]
