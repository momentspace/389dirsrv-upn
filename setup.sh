#!/bin/bash
set -e

# Path to the instance inf file
INF_FILE="/etc/dirsrv/setup/instance.inf"

# Instance name
INSTANCE_NAME="ds"

# Create the Directory Server instance
echo "Creating 389 DS instance..."
dscreate from-file "${INF_FILE}"

# Start the Directory Server instance
echo "Starting 389 DS instance..."
dsctl "${INSTANCE_NAME}" start

echo "Instance created and started. Waiting for it to be fully available..."
# Add a simple wait loop to ensure the server is up before proceeding.
# This is a basic check; a more robust check would try to connect.
while ! dsctl "${INSTANCE_NAME}" status | grep -q "is running"; do
    echo "Waiting for instance to start..."
    sleep 2
done

echo "389 DS instance is running."

# --- Configure ADDN Plugin ---
echo "Configuring ADDN plugin for UPN login..."

# Get the Directory Manager password from the inf file
DM_PASSWORD=$(grep -E '^root_password\s*=' "${INF_FILE}" | awk -F '= ' '{print $2}')

# Apply the LDIF files
ldapmodify -H ldapi://%2fvar%2frun%2fslapd-ds.socket -D "cn=Directory Manager" -w "${DM_PASSWORD}" -f /etc/dirsrv/setup/addn_plugin.ldif
ldapmodify -H ldapi://%2fvar%2frun%2fslapd-ds.socket -D "cn=Directory Manager" -w "${DM_PASSWORD}" -f /etc/dirsrv/setup/addn_mapping.ldif

# Restart the instance for the plugin to take effect
echo "Restarting instance to apply plugin configuration..."
dsctl "${INSTANCE_NAME}" restart

# Wait for it to restart
while ! dsctl "${INSTANCE_NAME}" status | grep -q "is running"; do
    echo "Waiting for instance to restart..."
    sleep 2
done

echo "Instance restarted. Setup complete."

# Stop the server and restart it in the foreground to keep the container alive
echo "Stopping daemon and restarting in foreground..."
dsctl "${INSTANCE_NAME}" stop
exec /usr/sbin/ns-slapd -D /etc/dirsrv/slapd-"${INSTANCE_NAME}" -d 0
