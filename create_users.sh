#!/bin/bash
set -e

# Ensure bash exists
if [ ! -f /bin/bash ]; then
    dnf install -y bash
fi

# Load public key from host
# Erorr para installar el Guess Additions
#PUB_KEY=$(cat /vagrant/project_key.pub)
PUB_KEY="ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDLkZYpV2C9VQSI3XbKtxmqMcEGa3TYshaYbyFOWgJTYcdJu7G7VyMPhqip9gc+aAJawk/J7mFtH2bqTyI5/whMpdywduci5qCe149xmGykgGddkDE9oVtisxqnqKjSVPtQ3wIPui5NW9tm91FmI2mmRdno2/v5mGGOla5I6xJu1rhEE6VjLJ2nyJ0kaQe/zCNDtnqTFv9tbK2zfwxm9HQxijx32ld1hGI7KMf/NiJ9M4v+KIR0kMlCDDt674Cpqg8hAopYjSTdPGglZtoQsWpRvHys8o/v3pAJ9ABwQKCGDkRM7Lrh3ujq0vgqIE7s0Ek5mXCLTlVVjiH0NcZJ8XdyLWqO/8oGvELkayAbt1IdkQIuOdhVwcShsX9Uv6ASjoHPwUxliqjUtaVdE8/ZOCBYFq5WWOfcD1Zik00djyRoh0hIOqLI4VDa+GUZWsZB1DtV9oEvKxNdB4cHCnkPwEit76KMb34IRM0S/xBPMWnIOZBiKcv0kXa7tRgu8fGuRM2D89W2Y4TZ60h39NMqHz40GFIpoNxuv2b5XSWEt1Kw7n54sO5eo7j/tbOJVaHmTTbdt407U1JI+A5VH/FOUSagwELpFQTC1lx/YvZZtSXqZUMqvIZCzrxxnbN//t2wRR/sXGjN2eWHgYToJFzSYmH4xQGft+I4NJJwEaRoU8gmrQ== balme@DESKTOP-PUC7RO5"

# Function to create a user safely
create_user() {
    USERNAME=$1
    PASSWORD=$2

    if ! id -u "$USERNAME" >/dev/null 2>&1; then
        useradd -m -s /bin/bash "$USERNAME"
        echo "$USERNAME:$PASSWORD" | chpasswd
        echo "Created user $USERNAME"
    else
        echo "User $USERNAME already exists"
    fi

    # Setup SSH access
    HOME_DIR="/home/$USERNAME"
    mkdir -p "$HOME_DIR/.ssh"
    echo "$PUB_KEY" > "$HOME_DIR/.ssh/authorized_keys"
    chown -R "$USERNAME:$USERNAME" "$HOME_DIR/.ssh"
    chmod 700 "$HOME_DIR/.ssh"
    chmod 600 "$HOME_DIR/.ssh/authorized_keys"
}

# Create users and configure SSH
create_user admin superman
create_user tester validaciones
create_user appUser aplicaciones