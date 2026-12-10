FROM qemux/qemu:latest

COPY docker/bloxos-entry.sh /usr/local/bin/bloxos-entry.sh
RUN chmod +x /usr/local/bin/bloxos-entry.sh

COPY output/qcow2/disk.qcow2 /opt/bloxos/disk.qcow2

ENTRYPOINT ["/usr/bin/tini", "-s", "/usr/local/bin/bloxos-entry.sh"]
