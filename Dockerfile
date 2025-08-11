FROM debian:bullseye-slim

ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
ENV PATH=$PATH:$JAVA_HOME/bin

# === Base packages ===
RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-11-jre \
    wget \
    unzip \
    ca-certificates \
    gnupg \
    fontconfig \
    fonts-dejavu \
    libcairo2 \
    libcups2 \
    libdbus-glib-1-2 \
    libglib2.0-0 \
    libgl1-mesa-glx \
    libsm6 \
    libxinerama1 \
    libxrandr2 \
    libxrender1 \
    libxext6 \
    libx11-6 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*


# === LibreOffice 6.4.6.2 (official DEB archive) ===
ENV LIBREOFFICE_VERSION=6.4.6.2
ENV LIBREOFFICE_URL=https://downloadarchive.documentfoundation.org/libreoffice/old/${LIBREOFFICE_VERSION}/deb/x86_64/LibreOffice_${LIBREOFFICE_VERSION}_Linux_x86-64_deb.tar.gz

RUN echo "Installing LibreOffice ${LIBREOFFICE_VERSION}..." && \
    wget $LIBREOFFICE_URL && \
    tar -xf LibreOffice_${LIBREOFFICE_VERSION}_Linux_x86-64_deb.tar.gz && \
    cd LibreOffice_${LIBREOFFICE_VERSION}_Linux_x86-64_deb/DEBS && \
    dpkg -i *.deb && apt-get install -f -y && \
    cd ../.. && \
    rm -rf LibreOffice_${LIBREOFFICE_VERSION}_Linux_x86-64_deb* && \
    ln -s /opt/libreoffice${LIBREOFFICE_VERSION%.*}/program/soffice /usr/bin/LibreOffice


# Clean up
#RUN rm -rf /tmp/LibreOffice_7.6.7.2* /var/lib/apt/lists/*

# Set default command to check soffice
CMD ["soffice", "--version"]
# Set up Tornado
# Create required directories
RUN set -e && \
    mkdir -p /docmosis-tornado && \
    mkdir -p /docmosis-template-store && \
    mkdir -p /root/.java/.userPrefs/com/docmosis/webserver && \
    echo "All required directories created successfully."

# Set working directory
WORKDIR /tmp

# Download and unpack Tornado
RUN set -e && \
    cd /tmp && \
    wget -q https://resources.docmosis.com/SoftwareDownloads/Tornado/2.9.0/docmosisTornado2.9.0.zip && \
    unzip -l docmosisTornado2.9.0.zip && \
    unzip docmosisTornado2.9.0.zip && \
    ls -l /tmp && \
    ls -l /tmp/docmosisTornado2.9.0.war && \
    mv /tmp/docmosisTornado2.9.0.war /docmosis-tornado/ && \
    chown root:root /docmosis-tornado/docmosisTornado2.9.0.war && \
    rm -rf /tmp/docmosisTornado2.9.0*
# === Fonts & Template Setup ===
COPY ./src/assets/parser-fonts/Tiempos /usr/share/fonts/Tiempos
COPY ./src/assets/parser-fonts/BERGAMOT_ORNAMENTS.TTF /usr/share/fonts/opentype
COPY ./src/assets/parser-fonts/Olondon_.otf /usr/share/fonts/
COPY ./prefs.xml /root/.java/.userPrefs/com/docmosis/webserver/
COPY ./src/lib/parser/docmosis-templates /docmosis-template-store
COPY ./javaLogging.properties /docmosis-tornado
##RUN fc-cache -f -v

ENV HOME=/docmosis-tornado
WORKDIR /docmosis-tornado

EXPOSE 8090
HEALTHCHECK CMD wget http://localhost:8090 -O /dev/null || exit 1

CMD ["java", "-Dport=8090", "-Djava.util.logging.config.file=javaLogging.properties", "-jar", "/docmosis-tornado/docmosisTornado2.9.0.war"]

