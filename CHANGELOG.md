# Changelog — Crew Commander [DG Fork]

## [1.2.1] - 2026-11-28
### Corrigido
- **Compatibilidade com Keepers (`lua/core.lua`):**
  - Exclui bots em `revive`, `act` ou bloqueados por `Keepers:can_change_state` no despacho `Alt + F`.
  - Libera modo `Keeper` via `Keepers:send_state(..., false)` e define `kpr_ordered_by_peer_id` para sincronizar ícones com clientes.
  - Anexa `follow` ao final da cadeia `followup_objective` (preservando objetivos protegidos por melee/vidro) e passa `bot_unit` em `is_interactable_unit_assigned`.

## [1.2.0] - 2026-11-27
### Adicionado
- **Suporte Completo para Clientes (Co-op):** Agora o amigo/cliente também pode usar a hotkey de deployable dos bots e o despacho rápido para objetivos (`Alt + F`), enviando a solicitação para o Host via `LuaNetworking` (`CrewCmd_Deploy` / `CrewCmd_Obj`) e recebendo notificações de volta (`CrewCmd_Notify`). No `Alt + F`, o bot retorna automaticamente para seguir o jogador que deu a ordem.

## [1.1.0] - 2026-11-27
### Adicionado
- Ícone oficial do mod (`logo.png`) exibido no gerenciador de mods do SuperBLT.
- Documentação completa (`README.md` e `CHANGELOG.md`).

### Resumo das Funcionalidades (desde 1.0.0)
- **Deployables Táticos para Bots:** Permite ordenar que os bots da equipe posicionem `doctor_bag`, `ammo_bag`, `grenade_crate` e `first_aid_kit` via tecla de atalho configurável.
- **Loja de Melhorias (Spending Cash):** Sistema de upgrades (Níveis 1 a 3) usando Spending Cash do jogador:
  - *Ammo Bag:* até 600% de capacidade + efeito *Bulletstorm*.
  - *Doctor Bag:* até 2 bolsas por bot.
  - *First Aid Kit:* até 14 kits com suporte a *Uppers Aced*.
  - *Ordnance Crate:* até 2 caixas por bot.
- **Despacho Rápido de Objetivos (`Alt + F`):** Integração com *Keepers* para enviar um bot automaticamente ao objetivo prioritário mais próximo (drills travadas, serras, hacks, disjuntores), com retorno automático ao modo seguir após concluir.
- **Auto-Updater:** Configurado para atualizações automáticas via SuperBLT (`dgmods-pd2/CrewCommander`).
