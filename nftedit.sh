#!/bin/bash
# Créé par Guillaume Darce
# Script d'édition du fichier de configuration de nftables de facon sécurisée

ORIG_CONF="/etc/nftables.conf"
TEMP_CONF=$(mktemp)                         # Crée un fichier temporaire
CONFIRM_FILE="/tmp/nftables_confirm_$$"     # Fichier de confirmation pour le rollback

# Copier de nftables.conf vers un fichier temporaire
cp "$ORIG_CONF" "$TEMP_CONF"

editor "$TEMP_CONF"

# Test de la nouvelle configuration
if ! nft -c -f "$TEMP_CONF"; then
    echo "Erreur de syntaxe dans le fichier de configuration."
    rm "$TEMP_CONF"
    exit 1
fi

# Appliquer la nouvelle configuration temporairement
nft -f "$TEMP_CONF"
echo "Configuration appliquée temporairement."

# Rollback après 30 secondes si pas de confirmation
(
    sleep 30
    if [ ! -f "$CONFIRM_FILE" ]; then
        echo "Aucune confirmation reçue. Restauration de la configuration précédente."
        nft -f "$ORIG_CONF"
        rm "$TEMP_CONF"
        echo "Configuration restaurée."
    else
        rm -f "$CONFIRM_FILE"
    fi
) &

# Demander confirmation à l'utilisateur
read -n 1 -t 30 -s -p "Confirmez-vous l'application de la nouvelle configuration ? (o/n) " CONFIRM
echo
if [[ "$CONFIRM" =~ ^[oO]$ ]]; then
    touch "$CONFIRM_FILE"
    cp "$TEMP_CONF" "$ORIG_CONF"
    echo "Configuration confirmée. La nouvelle configuration sera appliquée définitivement."
else
    echo "Configuration annulée. Restauration de la configuration précédente."
    nft -f "$ORIG_CONF"
    touch "$CONFIRM_FILE"
fi

# Nettoyage
sleep 1
rm -f "$TEMP_CONF"
