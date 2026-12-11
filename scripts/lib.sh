# shared helpers: ROUTER, SSH_PORT, SSH_USER; set SSHPASS to use a password (else ssh keys)
ROUTER=${ROUTER:-192.168.1.1}; SSH_PORT=${SSH_PORT:-22}; SSH_USER=${SSH_USER:-root}
SSH_OPTS=${SSH_OPTS:-"-o StrictHostKeyChecking=accept-new -p $SSH_PORT"}
rs() { if [ -n "$SSHPASS" ]; then sshpass -e ssh $SSH_OPTS "$SSH_USER@$ROUTER" "$@"; else ssh $SSH_OPTS "$SSH_USER@$ROUTER" "$@"; fi; }
