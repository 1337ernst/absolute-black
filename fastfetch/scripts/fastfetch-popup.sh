#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │     󰣇 FASTFETCH POPUP      │
#                           │     POPUP DE FASTFETCH     │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Small gap so fastfetch doesn't sit right against the prompt or the
# swaync button.
# Un poco de espacio para que fastfetch no quede pegado al prompt ni al boton de swaync.
printf '\n'

# @1337ernst  󰻞 : Show the system info with the Arch logo.
# Logo options. Swap "arch" for any of these: "arch_small" "arch2"
# "arch3" "archmerge" "archbox"
# Want to see more? Run: fastfetch --list-logos | grep -i arch
# Muestra la info del sistema con el logo de Arch.
# Opciones de logo, cambia "arch" por cualquiera de estos : "arch_small" "arch2"
# "arch3" "archmerge" "archbox"
# Quieres ver mas logos? corre: fastfetch --list-logos | grep -i arch
fastfetch --logo arch

cat >/dev/null
