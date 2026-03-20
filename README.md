# ForestAdventure (Roblox)

To jest prosty szkielet gry typu adventure: checkpointy w lesie, zapis postepu w `DataStore` i UI z celem.

## Co zrobic w Roblox Studio
1. Dodaj w `Workspace` obiekty:
   - `ForestExit` (Part) - meta (gracz wygrywa po dotknieciu)
   - checkpointy jako Part-y: np. `Checkpoint1`, `Checkpoint2`, `Checkpoint3`
2. Ustaw dla kazdego checkpointu atrybut:
   - `Attributes` -> `CheckpointId` (Number): np. 1, 2, 3
3. Wstaw skrypty:
   - `ServerScriptService` -> `ForestAdventure.server.lua`
   - `StarterPlayerScripts` -> `ForestUI.client.lua`

## Jak to dziala
- Po dotknieciu checkpointu serwer zapisuje numer i przenosi gracza.
- Po dotknieciu `ForestExit` serwer oznacza gre jako ukonczona i respawn ustawia na mete.

