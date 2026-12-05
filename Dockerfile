# Xray VLESS+WS image for Crane Cloud (Uganda/RENU)
# Built from scratch + alpine minirootfs; the workflow downloads the materials
# (alpine minirootfs 3.21.9 + Xray v26.11.9) with pinned sha256 checksums.
FROM scratch
ADD alpine-minirootfs-3.21.9-x86_64.tar.gz /
COPY --chmod=755 xray /usr/local/bin/xray
COPY geosite.dat /usr/local/share/xray/geosite.dat
COPY geoip.dat /usr/local/share/xray/geoip.dat
COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
ENTRYPOINT ["/entrypoint.sh"]
EXPOSE 8080
