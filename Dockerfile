#
# Dockerfile to create a customized Heritrix container image
#

# Step 1: Choose a stable base image with Java 8
# Using Eclipse Temurin (formerly AdoptOpenJDK) on Ubuntu Focal for a solid foundation.
FROM docker.io/eclipse-temurin:17-jdk-focal

# Create a non-root user for security
RUN groupadd -r heritrix && useradd -r -g heritrix heritrix

# Step 2: Install necessary tools and clean up
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    wget \
    unzip \
    net-tools \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Step 3: Set environment variables for easy configuration
# ENV HERITRIX_VERSION=3.4.0-20240909
ENV HERITRIX_VERSION=3.12.0
ENV HERITRIX_HOME=/opt/heritrix
ENV PATH=$HERITRIX_HOME/bin:$PATH
ENV JAVA_OPTS="-Xmx1G"

# Step 4: Download and install Heritrix
WORKDIR /tmp
RUN wget https://repo1.maven.org/maven2/org/archive/heritrix/heritrix/${HERITRIX_VERSION}/heritrix-${HERITRIX_VERSION}-dist.zip --no-check-certificate && \
    unzip heritrix-${HERITRIX_VERSION}-dist.zip && \
    mv heritrix-${HERITRIX_VERSION} ${HERITRIX_HOME} && \
    rm heritrix-${HERITRIX_VERSION}-dist.zip

# Step 5: Configure Heritrix
# Modify the default config to bind to all network interfaces (0.0.0.0)
# This allows the web UI to be accessed from outside the container.
# RUN echo "heritrix.web.bindHosts = 0.0.0.0" >> ${HERITRIX_HOME}/conf/heritrix.properties
# RUN echo "heritrix.web.use.https = false" >> ${HERITRIX_HOME}/conf/heritrix.properties
# RUN echo "heritrix.web.port = 8080" >> ${HERITRIX_HOME}/conf/heritrix.properties

# Step 6: Set up the entrypoint script
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Set ownership of the Heritrix home directory to the non-root user
# RUN chown -R heritrix:heritrix ${HERITRIX_HOME}

# Step 7: Define the data volume
# This ensures that job configurations, logs, and crawl data are persisted outside the container.
VOLUME ${HERITRIX_HOME}/jobs

# Step 8: Switch to the non-root user
# USER heritrix
WORKDIR ${HERITRIX_HOME}

# Step 9: Expose the web UI port
# EXPOSE 8443

# Step 10: Set the entrypoint and default command
# ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
# CMD ["bin/heritrix"]
# CMD ["heritrix", "-a", "admin:admin"]
CMD ["/usr/local/bin/entrypoint.sh"]