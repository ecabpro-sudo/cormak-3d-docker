FROM --platform=$BUILDPLATFORM python:3.14-alpine AS sdk
COPY requirements.txt /
RUN pip install --no-cache-dir --no-deps --only-binary=:all: --require-hashes --target /sdk -r /requirements.txt
FROM python:3.14-alpine AS runtime
RUN apk --no-cache --initdb --root /rootfs --keys-dir /etc/apk/keys --repositories-file /etc/apk/repositories add musl libssl3 libcrypto3 zlib ca-certificates-bundle libbz2 xz-libs libffi libexpat \
    && rm -rf /usr/local/lib/python3.14/site-packages/* /usr/local/lib/python3.14/ensurepip /usr/local/lib/python3.14/idlelib /usr/local/lib/python3.14/sqlite3 /usr/local/lib/python3.14/lib-dynload/_sqlite*
RUN mkdir -p /rootfs/tmp && chmod 1777 /rootfs/tmp
FROM scratch
COPY --from=runtime /rootfs/ /
COPY --from=runtime /usr/local/bin/python3.14 /usr/local/bin/python
COPY --from=runtime /usr/local/lib/libpython3.14.so.1.0 /usr/local/lib/
COPY --from=runtime /usr/local/lib/python3.14 /usr/local/lib/python3.14
ENV LD_LIBRARY_PATH=/usr/local/lib SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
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
