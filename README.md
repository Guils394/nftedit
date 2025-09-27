### NFTEDIT
Script d'édition du fichier /etc/nftables.conf de façon sécurisée et éviter un blocage d'accès en cas d'erreurs sur les règles de firewall.
- Créé une copie temporaire de nftables.conf pour l'édition
- A la sortie de l'éditeur, vérifie la syntaxe.
- Si la syntaxe est correcte, applique les règles du fichier temporaire
- Lance en tache de fond un processus de rollback avec sleep de 30s
- Demande à l'utilisateur de confirmer ses règles
- Si l'utilisateur confirme, créé un fichier de confirmation dans /tmp
- le processus de rollbak vérifie la présence du fichier de confirmation et s'il est absent recharge la configuration précédente
