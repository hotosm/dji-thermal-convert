# Download the DJI SDK at build time. See README.md for licence details.

ARG TSDK_URL=https://terra-1-g.djicdn.com/2640963bcd8e45c0a4f0cb9829739d6b/TSDK/v1.9/dji_thermal_sdk_v1.9_20260526.zip
ARG TSDK_SHA256=9345dc8d403ecc413c212e545d690b8bc843b3189157f3687bddd1c38e1d76eb


FROM --platform=linux/amd64 debian:trixie-slim AS sdk
ARG TSDK_URL
ARG TSDK_SHA256
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl unzip \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /tmp/tsdk.zip "$TSDK_URL" \
    && echo "$TSDK_SHA256  /tmp/tsdk.zip" | sha256sum -c - \
    && unzip -q /tmp/tsdk.zip -d /tmp \
    && mv /tmp/dji_thermal_sdk_* /tsdk \
    && chmod +x /tsdk/utility/bin/linux/release_x64/dji_irp


FROM --platform=linux/amd64 debian:trixie-slim AS release
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgomp1 libimage-exiftool-perl libtiff-tools \
    && rm -rf /var/lib/apt/lists/*
COPY --from=sdk /tsdk/License.txt /opt/dji-tsdk/License.txt
COPY --from=sdk /tsdk/utility/bin/linux/release_x64/dji_irp /tsdk/utility/bin/linux/release_x64/*.so* \
    /tsdk/utility/bin/linux/release_x64/libv_list.ini /opt/dji-tsdk/
COPY xmp.config /opt/dji-thermal-convert/
COPY dji-thermal-convert /usr/local/bin/
ENV PATH=/opt/dji-tsdk:$PATH \
    LD_LIBRARY_PATH=/opt/dji-tsdk
USER 1000:1000
ENTRYPOINT ["dji-thermal-convert"]


FROM release AS test
COPY --from=sdk /tsdk/dataset /dataset
COPY test.sh xmp.config /test/
WORKDIR /test
RUN ./test.sh /dataset
