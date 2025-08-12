# Use Rocky Linux 9 as the base image
FROM rockylinux:9

# Install 389 Directory Server and OpenLDAP client tools
RUN dnf install -y 389-ds-base openldap-clients && dnf clean all

# Create a directory for setup files
RUN mkdir -p /etc/dirsrv/setup
WORKDIR /etc/dirsrv/setup

# Copy setup files into the image
COPY instance.inf .
COPY setup.sh .
COPY addn_plugin.ldif .
COPY addn_mapping.ldif .

# Make the setup script executable
RUN chmod +x setup.sh

# Expose the standard LDAP port
EXPOSE 389

# Set the setup script as the entrypoint
ENTRYPOINT ["./setup.sh"]
