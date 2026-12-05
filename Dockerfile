FROM alpine:3.21

RUN apk add --no-cache openssh-server

COPY sshd_config /etc/ssh/sshd_config
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

EXPOSE 22
VOLUME ["/data"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
